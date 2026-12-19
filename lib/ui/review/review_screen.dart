/// One game's analysis: runs it if needed and shows each move's evaluation
/// and label as they arrive, with a summary. The full review layout (board,
/// eval bar, graph) replaces this list in M6.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../analysis/game_analyzer.dart';
import '../../analysis/game_positions.dart';
import '../../analysis/game_review.dart';
import '../../chesscom/models.dart';
import '../../data/database.dart';
import '../../data/repositories/analysis_store.dart';
import '../../engine/engine_factory.dart';
import '../../providers.dart';
import '../format.dart';
import 'analysis_runner.dart';
import 'move_labels.dart';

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
    // Labels are computed here, from the stored engine output, every time.
    final book = ref.watch(openingBookProvider).value;
    final review =
        book == null ? null : reviewGame(_positions, evals.values, book);
    final reviewed = review != null && review.moves.any((m) => m != null);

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
              itemCount: (_positions.plyCount + 1) ~/ 2 + 1,
              itemBuilder: (context, i) => i == 0
                  ? (reviewed
                      ? _Summary(
                          review: review,
                          whiteName: game.white.username,
                          blackName: game.black.username,
                          openingName: review.opening?.name ?? game.openingName,
                        )
                      : const SizedBox.shrink())
                  : _MoveRow(
                      number: i,
                      positions: _positions,
                      evals: evals,
                      review: review,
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

/// Accuracy and label counts for both players, chess.com style.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.review,
    required this.whiteName,
    required this.blackName,
    required this.openingName,
  });

  final GameReview review;
  final String whiteName;
  final String blackName;
  final String? openingName;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final figures = text.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    String acc(double? a) => a == null ? '–' : a.toStringAsFixed(1);

    TableRow row(Widget label, String white, String black, {TextStyle? style}) =>
        TableRow(children: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: label),
          Text(white, textAlign: TextAlign.end, style: style ?? figures),
          Text(black, textAlign: TextAlign.end, style: style ?? figures),
        ]);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (openingName != null) ...[
              Text(openingName!, style: text.titleSmall),
              const SizedBox(height: 12),
            ],
            Table(
              columnWidths: const {
                0: FlexColumnWidth(),
                1: FixedColumnWidth(96),
                2: FixedColumnWidth(96),
              },
              children: [
                row(const SizedBox(), whiteName, blackName,
                    style: text.labelLarge),
                row(Text('Accuracy', style: text.titleMedium),
                    acc(review.white.accuracy), acc(review.black.accuracy),
                    style: text.titleMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )),
                for (final label in MoveLabel.values)
                  row(
                    Row(children: [
                      _LabelDot(label),
                      const SizedBox(width: 8),
                      Text(label.title),
                    ]),
                    '${review.white.count(label)}',
                    '${review.black.count(label)}',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelDot extends StatelessWidget {
  const _LabelDot(this.label);

  final MoveLabel label;

  @override
  Widget build(BuildContext context) => Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: label.color, shape: BoxShape.circle),
        child: Text(
          label.symbol,
          style: const TextStyle(
            color: Color(0xFFFFFFFF),
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
}

/// "12. Nf3 +0.31   Nc6 ?? +2.80": each move with its label mark and the
/// evaluation after it.
class _MoveRow extends StatelessWidget {
  const _MoveRow({
    required this.number,
    required this.positions,
    required this.evals,
    required this.review,
  });

  final int number;
  final GamePositions positions;
  final Map<int, PositionEval> evals;
  final GameReview? review;

  Widget _move(BuildContext context, int ply) {
    if (ply >= positions.plyCount) return const Expanded(child: SizedBox());
    // The evaluation after the move is the evaluation of the next position.
    final after = evals[ply + 1];
    final label = review?.moves[ply]?.label;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(positions.sans[ply],
                style: text.bodyLarge?.copyWith(color: _notable(label))),
          ),
          SizedBox(
            width: 28,
            child: label == null || label.symbol.isEmpty
                ? null
                : Text(label.symbol,
                    style: text.labelLarge?.copyWith(
                        color: label.color, fontWeight: FontWeight.bold)),
          ),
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

  /// Colours the move itself only for labels worth noticing.
  static Color? _notable(MoveLabel? label) =>
      label == null || label.symbol.isEmpty ? null : label.color;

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
