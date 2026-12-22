import 'package:chess_review/analysis/game_analyzer.dart';
import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/repositories/analysis_store.dart';
import 'package:chess_review/engine/engine_config.dart';
import 'package:chess_review/engine/uci_engine.dart';
import 'package:chess_review/engine/uci_parser.dart';
import 'package:chess_review/ui/review/review_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const scholarsMate = '1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# 1-0';

ChessComGame game() => ChessComGame.fromJson({
      'url': 'https://www.chess.com/game/live/1',
      'pgn': scholarsMate,
      'rules': 'chess',
      'time_class': 'blitz',
      'white': {'username': 'w', 'rating': 1500, 'result': 'win'},
      'black': {'username': 'b', 'rating': 1500, 'result': 'checkmated'},
    });

/// Scores every position +20 cp for the side to move (second line -300).
/// Its best move is the played move at even plies (White) and a different
/// move at odd plies (Black).
class ScriptedEngine implements PositionEvaluator {
  ScriptedEngine({this.failAfter = 1 << 30, this.multiPvPrefersOther = false});

  static final _game = GamePositions.fromPgn(scholarsMate);
  static final _plyOf = {
    for (var i = 0; i < _game.fens.length; i++) _game.fens[i]: i,
  };

  final int failAfter;

  /// With MultiPV 2, rank another move (+30) above the best move (+20).
  final bool multiPvPrefersOther;
  final calls = <({int ply, int multiPv})>[];

  @override
  Future<EngineResult> analyse(String fen,
      {required int nodes, int multiPv = 1}) async {
    if (calls.length >= failAfter) throw const AnalysisCancelled();
    final ply = _plyOf[fen]!;
    calls.add((ply: ply, multiPv: multiPv));
    final best = ply.isEven ? _game.moves[ply] : 'a7a6';
    if (multiPv == 2 && multiPvPrefersOther) {
      return EngineResult(
        lines: [
          UciInfo(depth: 18, multiPv: 1, score: const UciScore.cp(30),
              pv: const ['h2h3'], nodes: nodes),
          UciInfo(depth: 18, multiPv: 2, score: const UciScore.cp(20),
              pv: [best], nodes: nodes),
        ],
        bestMove: 'h2h3',
        elapsed: const Duration(milliseconds: 10),
      );
    }
    return EngineResult(
      lines: [
        for (var k = 1; k <= multiPv; k++)
          UciInfo(
            depth: 18,
            multiPv: k,
            score: UciScore.cp(k == 1 ? 20 : -300),
            pv: [k == 1 ? best : 'h2h3'],
            nodes: nodes,
          ),
      ],
      bestMove: best,
      elapsed: const Duration(milliseconds: 10),
    );
  }

  int count(int multiPv) => calls.where((c) => c.multiPv == multiPv).length;
}

void main() {
  late AppDatabase db;
  late AnalysisStore store;
  late GameAnalyzer analyzer;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = AnalysisStore(db);
    analyzer = GameAnalyzer(store);
  });
  tearDown(() => db.close());

  test('pass 1 on every position, final mate scored without the engine, '
      'pass 2 only where the best move was played', () async {
    final engine = ScriptedEngine();
    final progress =
        await analyzer.run(game(), engine, username: 'W').toList();

    expect(progress.last.phase, AnalysisPhase.done);
    final evals = await store.positions('1');
    expect(evals, hasLength(8)); // start + 7 moves
    expect(evals.last.terminal, 'checkmate');
    expect(engine.count(1), 7); // the mate position isn't searched

    // White found the best move at plies 0, 2, 4, 6 in a close position.
    expect(engine.count(2), 4);
    expect([for (final e in evals) e.secondDone],
        [true, false, true, false, true, false, true, false]);
    expect(evals[0].secondCp, -300); // White's view of White's 2nd-best line
    expect(evals[1].cp, -20); // Black to move: +20 for Black

    final row = (await store.get('1'))!;
    expect(row.complete, isTrue);
    expect(row.username, 'w');
  });

  test('pass 2 keeps the best line that is not the played move', () async {
    await analyzer
        .run(game(), ScriptedEngine(multiPvPrefersOther: true), username: 'w')
        .drain<void>();
    final evals = await store.positions('1');
    expect(evals[0].secondMove, 'h2h3');
    expect(evals[0].secondCp, 30);
  });

  test('an interrupted analysis resumes without repeating work', () async {
    await expectLater(
      analyzer.run(game(), ScriptedEngine(failAfter: 3), username: 'w').drain<void>(),
      throwsA(isA<AnalysisCancelled>()),
    );
    expect(await store.positions('1'), hasLength(3));
    expect((await store.get('1'))!.complete, isFalse);

    final second = ScriptedEngine();
    await analyzer.run(game(), second, username: 'w').drain<void>();
    expect(second.count(1), 4); // plies 3..6; the mate needs no search
    expect((await store.get('1'))!.complete, isTrue);
  });

  test('changed engine settings start over, keeping the star', () async {
    await analyzer.run(game(), ScriptedEngine(), username: 'w').drain<void>();
    await store.setStarred('1', true);

    final newer = GameAnalyzer(store,
        settings: const EngineSettings(
          engineId: 'x',
          nnueName: 'y',
          nodeBudget: 5,
          secondPassNodeBudget: 5,
        ));
    final engine = ScriptedEngine();
    await newer.run(game(), engine, username: 'w').drain<void>();
    expect(engine.count(1), 7);
    final row = (await store.get('1'))!;
    expect(row.nodeBudget, 5);
    expect(row.starred, isTrue);
  });

  test('a half-finished analysis keeps the depth it started with', () async {
    GameAnalyzer at(EngineDepth d) =>
        GameAnalyzer(store, settings: EngineSettings.forDepth(d));
    await expectLater(
      at(EngineDepth.standard)
          .run(game(), ScriptedEngine(failAfter: 3), username: 'w')
          .drain<void>(),
      throwsA(isA<AnalysisCancelled>()),
    );
    final engine = ScriptedEngine();
    await at(EngineDepth.deep).run(game(), engine, username: 'w').drain<void>();
    expect(engine.count(1), 4, reason: 'the first 3 positions are kept');
    final row = (await store.get('1'))!;
    expect(row.nodeBudget, EngineDepth.standard.nodes);

    // Finished: shown with a note, and re-analysed at the new depth if asked.
    final deep = EngineSettings.forDepth(EngineDepth.deep);
    expect(staleNote(row, deep), 'Analysed at Standard depth');
    expect(
      staleNote(row, EngineSettings.forDepth(EngineDepth.standard)),
      isNull,
    );
    expect(
      staleNote(row.copyWith(engineId: 'old'), deep),
      'Analysed with an older engine version',
    );
    await at(EngineDepth.deep)
        .run(game(), ScriptedEngine(), username: 'w')
        .drain<void>();
    expect((await store.get('1'))!.nodeBudget, EngineDepth.deep.nodes);
  });
}
