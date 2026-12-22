/// One game's review: runs the analysis if needed (pausing in the
/// background) and shows the review as results arrive.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../analysis/game_analyzer.dart';
import '../../analysis/game_positions.dart';
import '../../analysis/game_review.dart';
import '../../chesscom/models.dart';
import '../../chesscom/pasted_game.dart';
import '../../data/database.dart';
import '../../data/repositories/analysis_store.dart';
import '../../engine/engine_config.dart';
import '../../engine/engine_factory.dart';
import '../../providers.dart';
import '../format.dart';
import '../widgets/profile_avatar.dart';
import '../theme/app_theme.dart';
import 'analysis_runner.dart';
import 'review_view.dart';

/// Why a finished analysis differs from what [now] would give, or null.
String? staleNote(AnalysisRow row, EngineSettings now) {
  if (!row.complete || now.matches(row)) return null;
  final depth = now.depthOf(row);
  return depth == null
      ? 'Analysed with an older engine version'
      : 'Analysed at ${depth.label} depth';
}

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.game, required this.username});

  final ChessComGame game;
  final String username;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  late final GamePositions _positions = GamePositions.fromPgn(widget.game.pgn);
  late final AnalysisRunner _runner = _createRunner();

  AnalysisRunner _createRunner() {
    // Read here, not in the callbacks: the last one comes after dispose.
    final store = ref.read(settingsStoreProvider);
    var threads = defaultThreads();
    return AnalysisRunner(
      analyzer: ref.read(gameAnalyzerProvider),
      game: widget.game,
      username: widget.username,
      startEngine: () async {
        threads = (await store.load()).threads ?? defaultThreads();
        return startAnalysisEngine(threads: threads);
      },
      onSpeed: (speed) => store.setEngineSpeed(threads, speed),
    );
  }

  late final AppLifecycleListener _lifecycle;

  /// True once the user (or opening an unfinished analysis) asked for a run;
  /// backgrounding pauses it and coming back resumes it.
  bool _wanted = false;

  /// The board turned to the other side (options menu).
  bool _flipped = false;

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
    final game = widget.game;
    await store.adoptPasted(
      game,
      pastedId(game.white.username, game.black.username, _positions),
    );
    final row = await store.get(widget.game.id);
    if (row != null) await store.touch(widget.game.id);
    // An unfinished analysis made with older settings is restarted by the
    // analyser; a finished one is kept until the user asks to re-analyse.
    if (row == null || !row.complete) {
      _analyse();
      return;
    }
    // Finished with the current engine, but from before the pass-2 window
    // was widened: fill in the few missing positions.
    if (_runner.analyzer.settings.matches(row) &&
        _runner.analyzer.missesSecondPass(
          widget.game,
          await store.positions(widget.game.id),
        )) {
      if (mounted) _analyse();
    }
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
      for (final e
          in ref.watch(positionEvalsProvider(game.id)).value ??
              const <PositionEval>[])
        e.ply: e,
    };
    final stale = row == null
        ? null
        : staleNote(row, _runner.analyzer.settings);
    // Labels are computed here, from the stored engine output, every time.
    final book = ref.watch(openingBookProvider).value;
    final review = book == null
        ? null
        : reviewGame(
            _positions,
            evals.values,
            book,
            whiteRating: game.white.rating == 0 ? null : game.white.rating,
            blackRating: game.black.rating == 0 ? null : game.black.rating,
          );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ProfileAvatar(
              username: opp.username,
              white: !asWhite,
              lookUp: game.chessComPlayers,
            ),
            const SizedBox(width: 12),
            if (game.chessComPlayers) ProfileTitle(username: opp.username),
            Flexible(
              child: Text(opp.username, overflow: TextOverflow.ellipsis),
            ),
            if (game.chessComPlayers)
              ProfileFlag(username: opp.username, size: 16),
          ],
        ),
        actions: [
          if (row != null)
            IconButton(
              tooltip: row.starred
                  ? 'Unstar'
                  : 'Star (never removed to save space)',
              icon: AnimatedSwitcher(
                duration: AppDurations.press,
                transitionBuilder: (c, a) =>
                    ScaleTransition(scale: a, child: c),
                child: Icon(
                  row.starred ? Icons.star_rounded : Icons.star_outline_rounded,
                  key: ValueKey(row.starred),
                  color: row.starred ? context.colors.accent : null,
                ),
              ),
              onPressed: () => ref
                  .read(analysisStoreProvider)
                  .setStarred(game.id, !row.starred),
            ),
          PopupMenuButton<void>(
            tooltip: 'Options',
            icon: const Icon(Icons.more_vert_rounded),
            position: PopupMenuPosition.under,
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: () => setState(() => _flipped = !_flipped),
                child: const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.swap_vert_rounded),
                  title: Text('Flip board'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _StatusBar(runner: _runner, row: row),
          if (fastEngine) const _TestEngineNote(),
          if (stale != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                  child: Row(
                    children: [
                      const Icon(Icons.history_rounded, size: 18),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          stale,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      TextButton(
                        onPressed: _analyse,
                        child: const Text('Re-analyse'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: ReviewView(
              game: game,
              positions: _positions,
              evals: evals,
              review: review,
              userIsWhite: asWhite,
              flipped: _flipped,
              profiles: {
                for (final p in [
                  if (game.chessComPlayers) ...[game.white, game.black],
                ])
                  p.username.toLowerCase(): ?ref
                      .watch(profileProvider(p.username.toLowerCase()))
                      .value,
              },
              onMoveSound: ref.watch(settingsProvider).value?.moveSounds ?? true
                  ? ref.read(moveSoundsProvider).play
                  : null,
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
      listenable: Listenable.merge([
        runner.progress,
        runner.error,
        runner.running,
      ]),
      builder: (context, _) {
        return AnimatedSize(
          duration: AppDurations.enter,
          curve: appCurve,
          alignment: Alignment.topCenter,
          child: _content(context),
        );
      },
    );
  }

  Widget _content(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final error = runner.error.value;
    if (error != null) {
      return ListTile(
        leading: Icon(
          Icons.error_outline,
          color: Theme.of(context).colorScheme.error,
        ),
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
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: LinearProgressIndicator(
          minHeight: 3,
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      );
    }
    final label = switch (p.phase) {
      AnalysisPhase.firstPass => 'Analysing position ${p.done} of ${p.total}',
      AnalysisPhase.secondPass =>
        'Checking best moves: ${p.done} of ${p.total}',
      AnalysisPhase.done => 'Done',
    };
    final left = runner.remaining;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            left == null
                ? label
                : '$label · about ${formatDuration(left)} left',
            style: text.bodySmall?.copyWith(fontFeatures: tabular),
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(end: p.total == 0 ? 0 : p.done / p.total),
            duration: AppDurations.enter,
            curve: appCurve,
            builder: (context, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 3,
              borderRadius: const BorderRadius.all(Radius.circular(2)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Emulator builds (FAST_ENGINE) search a fiftieth of the real budget, so
/// their labels are rough: said plainly, so they aren't judged as real.
class _TestEngineNote extends StatelessWidget {
  const _TestEngineNote();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: context.colors.raised,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Text(
      'Test engine: labels are rough on the emulator',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: context.colors.textSecondary),
    ),
  );
}
