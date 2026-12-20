/// Owns the engine while one game is being analysed.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../analysis/game_analyzer.dart';
import '../../chesscom/models.dart';
import '../../engine/uci_engine.dart';

class AnalysisRunner {
  AnalysisRunner({
    required this.analyzer,
    required this.game,
    required this.username,
    required this.startEngine,
    this.keepScreenOn = true,
  });

  final GameAnalyzer analyzer;
  final ChessComGame game;
  final String username;
  final Future<UciEngine> Function() startEngine;
  final bool keepScreenOn;

  final progress = ValueNotifier<AnalysisProgress?>(null);
  final error = ValueNotifier<Object?>(null);
  final running = ValueNotifier<bool>(false);

  /// Seconds per position in the current phase, for the time estimate.
  final _times = <Duration>[];
  final _clock = Stopwatch();

  UciEngine? _engine;
  StreamSubscription<AnalysisProgress>? _sub;
  Future<void>? _stopping;

  /// Bumped by every [start] and [pause], so a start whose engine arrives
  /// after a pause (or after a newer start) knows it is stale.
  int _generation = 0;

  /// Estimated time left in the current phase, once a few positions are done.
  Duration? get remaining {
    final p = progress.value;
    if (p == null || _times.length < 3) return null;
    final recent = _times.length > 20
        ? _times.sublist(_times.length - 20)
        : _times;
    final avg = recent.fold(Duration.zero, (a, b) => a + b) ~/ recent.length;
    return avg * (p.total - p.done);
  }

  /// Starts or resumes. Does nothing if already running.
  Future<void> start() async {
    await _stopping;
    if (running.value) return;
    running.value = true;
    error.value = null;
    final generation = ++_generation;
    final UciEngine engine;
    try {
      engine = await startEngine();
    } catch (e) {
      if (generation == _generation) {
        running.value = false;
        error.value = e;
      }
      return;
    }
    if (generation != _generation || !running.value) {
      // pause() (and maybe a newer start()) came while the engine was
      // starting: this one is stale.
      await engine.dispose();
      return;
    }
    _engine = engine;
    if (keepScreenOn) unawaited(WakelockPlus.enable());
    _times.clear();
    _clock
      ..reset()
      ..start();
    AnalysisPhase? phase;
    _sub = analyzer
        .run(game, _engine!, username: username)
        .listen(
          (p) {
            if (p.phase != phase) {
              phase = p.phase;
              _times.clear();
            } else {
              _times.add(_clock.elapsed);
            }
            _clock
              ..reset()
              ..start();
            progress.value = p;
          },
          onError: (Object e) {
            if (e is! AnalysisCancelled) error.value = e;
            unawaited(_release());
          },
          onDone: () => unawaited(_release()),
          cancelOnError: true,
        );
  }

  /// Stops the engine; [start] resumes from the last saved position.
  Future<void> pause() => _stopping ??= () async {
    _generation++;
    running.value = false;
    _engine?.stop();
    try {
      // Cancelling re-throws the error the analyser ends with, which is
      // the AnalysisCancelled caused by stop() above. The engine must be
      // released regardless, or the next start() can't create one.
      await _sub?.cancel();
    } on AnalysisCancelled {
      // Expected.
    } finally {
      await _release();
    }
  }().whenComplete(() => _stopping = null);

  Future<void> dispose() async {
    await pause();
    progress.dispose();
    error.dispose();
    running.dispose();
  }

  Future<void> _release() async {
    _sub = null;
    final e = _engine;
    _engine = null;
    running.value = false;
    if (keepScreenOn) unawaited(WakelockPlus.disable());
    await e?.dispose();
  }
}
