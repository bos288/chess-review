/// One game's analysis: runs it if needed and shows each move's evaluation
/// as it arrives. The full review layout (board, eval bar, graph, labels)
/// replaces the move list in M6.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../analysis/game_analyzer.dart';
import '../../analysis/game_positions.dart';
import '../../chesscom/models.dart';
import '../../data/database.dart';
import '../../data/repositories/analysis_store.dart';
import '../../engine/engine_factory.dart';
import '../../providers.dart';
import '../format.dart';
import 'analysis_runner.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.game, required this.username});

  final ChessComGame game;
  final String username;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  late final GamePositions _positions = GamePositions.fromPgn(widget.game.pgn);
  late final AnalysisRunner _runner = AnalysisRunner(
    analyzer: ref.read(gameAnalyzerProvider),
    game: widget.game,
    username: widget.username,
    startEngine: startAnalysisEngine,
  );
  late final AppLifecycleListener _lifecycle;

  /// True once the user (or opening an unfinished analysis) asked for a run;
  /// backgrounding pauses it and coming back resumes it.
  bool _wanted = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(_runner.pause()),
      onShow: () {
        if (_wanted) unawaited(_runner.start());
      },
    );
    unawaited(_decide());
  }

  /// Runs automatically unless a complete analysis exists. A complete but
  /// stale one is shown as it is, with an offer to re-analyse.
  Future<void> _decide() async {
    final store = ref.read(analysisStoreProvider);
    final row = await store.get(widget.game.id);
    if (row != null) await store.touch(widget.game.id);
    // An unfinished analysis made with older settings is restarted by the
    // analyser; a finished one is kept until the user asks to re-analyse.
    if (row == null || !row.complete) _analyse();
  }

  void _analyse() {
    _wanted = true;
    unawaited(_runner.start());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_runner.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final asWhite = game.playedWhite(widget.username);
    final opp = asWhite ? game.black : game.white;
    final row = ref.watch(analysisRowProvider(game.id)).value;
    final evals = {
      for (final e in ref.watch(positionEvalsProvider(game.id)).value ?? const <PositionEval>[])
        e.ply: e,
    };
    final stale =
        row != null && row.complete && !EngineSettings.current.matches(row);

    return Scaffold(
      appBar: AppBar(title: Text('vs ${opp.username}')),
      body: Column(
        children: [
          _StatusBar(runner: _runner, row: row),
          if (stale)
            MaterialBanner(
              content: const Text('Analysed with an older engine version.'),
              actions: [
                TextButton(onPressed: _analyse, child: const Text('Re-analyse')),
              ],
            ),
          Expanded(
            child: ListView.builder(
              itemCount: (_positions.plyCount + 1) ~/ 2,
              itemBuilder: (context, i) => _MoveRow(
                number: i + 1,
                positions: _positions,
                evals: evals,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.runner, required this.row});

  final AnalysisRunner runner;
  final AnalysisRow? row;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([runner.progress, runner.error, runner.running]),
      builder: (context, _) {
        final error = runner.error.value;
        if (error != null) {
          return ListTile(
            leading: Icon(Icons.error_outline,
                color: Theme.of(context).colorScheme.error),
            title: const Text('Analysis stopped with an error'),
            subtitle: Text('$error', maxLines: 3),
            trailing: TextButton(
              onPressed: runner.start,
              child: const Text('Retry'),
            ),
          );
        }
        final p = runner.progress.value;
        if (row?.complete == true && !runner.running.value) {
          return const SizedBox.shrink();
        }
        if (!runner.running.value || p == null) {
          return const LinearProgressIndicator();
        }
        final label = switch (p.phase) {
          AnalysisPhase.firstPass => 'Analysing position ${p.done} of ${p.total}',
          AnalysisPhase.secondPass =>
            'Checking best moves: ${p.done} of ${p.total}',
          AnalysisPhase.done => 'Done',
        };
        final left = runner.remaining;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(left == null ? label : '$label · about ${formatDuration(left)} left'),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: p.total == 0 ? null : p.done / p.total,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "12. Nf3 +0.31   Nc6 +0.28": each move with the evaluation after it.
class _MoveRow extends StatelessWidget {
  const _MoveRow({
    required this.number,
    required this.positions,
    required this.evals,
  });

  final int number;
  final GamePositions positions;
  final Map<int, PositionEval> evals;

  Widget _move(BuildContext context, int ply) {
    if (ply >= positions.plyCount) return const Expanded(child: SizedBox());
    // The evaluation after the move is the evaluation of the next position.
    final after = evals[ply + 1];
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Row(
        children: [
          SizedBox(width: 64, child: Text(positions.sans[ply], style: text.bodyLarge)),
          Text(
            after == null
                ? '…'
                : formatEval(
                    terminal: after.terminal,
                    cp: after.cp,
                    mate: after.mate,
                    whiteToMove: GamePositions.whiteToMove(positions.fens[ply + 1]),
                  ),
            style: text.bodyMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final whitePly = (number - 1) * 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text('$number.')),
          _move(context, whitePly),
          _move(context, whitePly + 1),
        ],
      ),
    );
  }
}
