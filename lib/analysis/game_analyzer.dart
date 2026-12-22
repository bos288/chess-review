/// Runs the two analysis passes over a game and saves each result as it
/// arrives, so an interrupted analysis resumes where it stopped.
library;

import 'package:drift/drift.dart' show Value;

import '../chesscom/models.dart';
import '../data/database.dart';
import '../data/repositories/analysis_store.dart';
import '../engine/uci_engine.dart';
import 'game_positions.dart';
import 'thresholds.dart';
import 'win_probability.dart';

enum AnalysisPhase { firstPass, secondPass, done }

class AnalysisProgress {
  const AnalysisProgress(this.phase, this.done, this.total);

  final AnalysisPhase phase;

  /// Positions finished in this phase, out of [total].
  final int done;
  final int total;
}

class GameAnalyzer {
  GameAnalyzer(
    this._store, {
    this.settings = EngineSettings.current,
    this.afterComplete,
    this.secondPassWindow = (secondPassMinWin, secondPassMaxWin),
  });

  /// The mover's win probability range that gets pass 2. Calibration widens
  /// it to every position to see where chess.com finds great moves.
  final (double, double) secondPassWindow;

  /// Called after an analysis finishes (the storage limit check).
  final Future<void> Function()? afterComplete;

  final AnalysisStore _store;
  final EngineSettings settings;

  /// Analyses [game] with [engine], resuming a matching partial analysis.
  ///
  /// An unfinished analysis made at another depth level is finished at that
  /// level. Any other analysis made with different [settings] is discarded and
  /// started over; callers decide whether to call this for a stale complete
  /// analysis (CLAUDE.md: never force re-analysis).
  ///
  /// Cancel by cancelling the subscription and stopping the engine; the
  /// pending search then fails with [AnalysisCancelled].
  Stream<AnalysisProgress> run(
    ChessComGame game,
    PositionEvaluator engine, {
    required String username,
  }) async* {
    final g = GamePositions.fromPgn(game.pgn);
    final row = await _store.get(game.id);
    var settings = this.settings;
    final startedAt = row == null || row.complete
        ? null
        : settings.depthOf(row);
    if (startedAt != null) settings = EngineSettings.forDepth(startedAt);
    if (row == null || !settings.matches(row) || row.plyCount != g.plyCount) {
      await _store.start(
        game,
        username: username,
        plyCount: g.plyCount,
        settings: settings,
      );
    }

    final evals = {for (final p in await _store.positions(game.id)) p.ply: p};
    final total1 = g.plyCount + 1;

    // ---- Pass 1: every position, single PV ----
    yield AnalysisProgress(AnalysisPhase.firstPass, evals.length, total1);
    for (var ply = 0; ply <= g.plyCount; ply++) {
      if (evals.containsKey(ply)) continue;
      final row = await _pass1(game.id, ply, g, engine, settings.nodeBudget);
      await _store.savePass1(row);
      evals[ply] = _toEval(row);
      yield AnalysisProgress(AnalysisPhase.firstPass, evals.length, total1);
    }

    // ---- Pass 2: MultiPV 2 where the player found the best move ----
    final candidates = [
      for (var ply = 0; ply < g.plyCount; ply++)
        if (_isCandidate(evals[ply]!, g, ply)) ply,
    ];
    var done = candidates.where((p) => evals[p]!.secondDone).length;
    yield AnalysisProgress(AnalysisPhase.secondPass, done, candidates.length);
    for (final ply in candidates) {
      if (evals[ply]!.secondDone) continue;
      final fen = g.fens[ply];
      final r = await engine.analyse(
        fen,
        nodes: settings.secondPassNodeBudget,
        multiPv: 2,
      );
      // The best line that doesn't start with the played move: usually line
      // 2, but this search may rank another move above the played one.
      final played = g.moves[ply];
      final second = r.lines
          .where((l) => l.pv.isNotEmpty && l.pv.first != played)
          .firstOrNull;
      final score = second?.score.forWhite(
        whiteToMove: GamePositions.whiteToMove(fen),
      );
      await _store.savePass2(
        game.id,
        ply,
        secondMove: second?.pv.first,
        secondCp: score?.cp,
        secondMate: score?.mate,
      );
      done++;
      yield AnalysisProgress(AnalysisPhase.secondPass, done, candidates.length);
    }

    await _store.markComplete(game.id);
    await afterComplete?.call();
    yield const AnalysisProgress(AnalysisPhase.done, 1, 1);
  }

  Future<PositionEvalsCompanion> _pass1(
    String gameId,
    int ply,
    GamePositions g,
    PositionEvaluator engine,
    int nodes,
  ) async {
    // Only the final position can have no legal moves; score it directly.
    if (ply == g.plyCount && !g.finalPosition.hasSomeLegalMoves) {
      return PositionEvalsCompanion.insert(
        gameId: gameId,
        ply: ply,
        terminal: Value(
          g.finalPosition.isCheckmate ? 'checkmate' : 'stalemate',
        ),
      );
    }
    final fen = g.fens[ply];
    final r = await engine.analyse(fen, nodes: nodes);
    final best = r.lines.first;
    final score = best.score.forWhite(
      whiteToMove: GamePositions.whiteToMove(fen),
    );
    return PositionEvalsCompanion.insert(
      gameId: gameId,
      ply: ply,
      cp: Value(score.cp),
      mate: Value(score.mate),
      bestMove: Value(r.bestMove),
      pv: Value(best.pv.join(' ')),
      depth: Value(best.depth),
      nodes: Value(r.nodes),
    );
  }

  /// Whether a finished analysis lacks pass 2 at positions the current
  /// window wants: analyses from before the window was widened. [run] fills
  /// in only those positions.
  bool missesSecondPass(ChessComGame game, Iterable<PositionEval> positions) {
    final g = GamePositions.fromPgn(game.pgn);
    final evals = {for (final p in positions) p.ply: p};
    for (var ply = 0; ply < g.plyCount; ply++) {
      final e = evals[ply];
      if (e != null && !e.secondDone && _isCandidate(e, g, ply)) return true;
    }
    return false;
  }

  bool _isCandidate(PositionEval e, GamePositions g, int ply) {
    if (e.bestMove != g.moves[ply]) return false;
    final whiteToMove = GamePositions.whiteToMove(g.fens[ply]);
    final white = storedWhiteWin(
      terminal: e.terminal,
      cp: e.cp,
      mate: e.mate,
      whiteToMove: whiteToMove,
    );
    final mover = whiteToMove ? white : 1 - white;
    return mover >= secondPassWindow.$1 && mover <= secondPassWindow.$2;
  }

  static PositionEval _toEval(PositionEvalsCompanion c) => PositionEval(
    gameId: c.gameId.value,
    ply: c.ply.value,
    terminal: c.terminal.present ? c.terminal.value : null,
    cp: c.cp.present ? c.cp.value : null,
    mate: c.mate.present ? c.mate.value : null,
    bestMove: c.bestMove.present ? c.bestMove.value : null,
    pv: c.pv.present ? c.pv.value : '',
    depth: c.depth.present ? c.depth.value : 0,
    nodes: c.nodes.present ? c.nodes.value : 0,
    secondDone: false,
  );
}
