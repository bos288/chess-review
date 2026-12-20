/// The only place the app talks to Stockfish.
///
/// [UciEngine] runs one search at a time over any [UciProcess]. In the app
/// that's [StockfishProcess] (package:multistockfish); tests use a fake.
library;

import 'dart:async';

import 'package:multistockfish/multistockfish.dart';

import 'engine_config.dart';
import 'uci_parser.dart';

/// A running UCI engine: lines in, lines out.
abstract interface class UciProcess {
  void send(String command);
  Stream<String> get output;
  Future<void> dispose();
}

/// [UciProcess] backed by multistockfish. Only one can be live at a time.
class StockfishProcess implements UciProcess {
  StockfishProcess._(this._sf, this._released);

  final Stockfish _sf;
  final Completer<void> _released;

  /// Completes when the last engine started has been disposed.
  static Future<void> _slot = Future.value();

  /// Starts Stockfish 19. Pass [nnuePath] for the full network; without it
  /// the small embedded network is used (development only).
  ///
  /// multistockfish refuses a second live engine, so this waits until the
  /// previous one has been disposed (leaving one screen and opening another
  /// while the old engine is still shutting down).
  static Future<StockfishProcess> start({String? nnuePath}) async {
    final previous = _slot;
    final released = Completer<void>();
    _slot = released.future;
    await previous;
    try {
      final sf = await Stockfish.create(
        flavor: nnuePath == null
            ? StockfishFlavor.light
            : StockfishFlavor.latestNoNNUE,
        nnuePath: nnuePath,
      );
      return StockfishProcess._(sf, released);
    } catch (_) {
      released.complete();
      rethrow;
    }
  }

  @override
  void send(String command) => _sf.stdin = command;

  @override
  Stream<String> get output => _sf.stdout;

  @override
  Future<void> dispose() async {
    try {
      await _sf.dispose();
    } finally {
      if (!_released.isCompleted) _released.complete();
    }
  }
}

/// The outcome of one search.
class EngineResult {
  const EngineResult({
    required this.lines,
    required this.bestMove,
    required this.elapsed,
  });

  /// Best line first (multipv 1), then multipv 2, ... Scores are from the
  /// side to move's view, as UCI reports them. Empty if the position has no
  /// legal moves.
  final List<UciInfo> lines;

  /// UCI move, or null if the position has no legal moves.
  final String? bestMove;
  final Duration elapsed;

  int get nodes => lines.isEmpty ? 0 : (lines.first.nodes ?? 0);
  int get depth => lines.isEmpty ? 0 : lines.first.depth;
  int get nps =>
      elapsed.inMilliseconds == 0 ? 0 : nodes * 1000 ~/ elapsed.inMilliseconds;
}

/// Thrown by [UciEngine.analyse] when the search was cancelled with
/// [UciEngine.stop] or [UciEngine.dispose].
class AnalysisCancelled implements Exception {
  const AnalysisCancelled();
  @override
  String toString() => 'AnalysisCancelled';
}

/// What analysis needs from an engine. [UciEngine] is the real one.
abstract interface class PositionEvaluator {
  Future<EngineResult> analyse(String fen, {required int nodes, int multiPv});
}

class UciEngine implements PositionEvaluator {
  UciEngine(this._process) {
    _sub = _process.output.listen(_onLine);
  }

  final UciProcess _process;
  late final StreamSubscription<String> _sub;

  Completer<void>? _ready;
  _Search? _search;
  Future<void> _queue = Future.value();
  int _multiPv = 1;
  bool _disposed = false;

  /// [stop] arrived between searches: the next search is cancelled before
  /// it starts, instead of running its whole node budget.
  bool _stopRequested = false;

  /// Sets threads and hash and waits until the engine is ready.
  Future<void> configure({required int threads, int hash = hashMb}) async {
    _process.send('setoption name Threads value $threads');
    _process.send('setoption name Hash value $hash');
    _process.send('setoption name MultiPV value 1');
    _multiPv = 1;
    await _isReady();
  }

  /// Searches [fen] for exactly [nodes] nodes and returns the final lines.
  /// Calls are queued: one search runs at a time.
  @override
  Future<EngineResult> analyse(
    String fen, {
    required int nodes,
    int multiPv = 1,
  }) {
    final result = _queue.then((_) => _analyse(fen, nodes, multiPv));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<EngineResult> _analyse(String fen, int nodes, int multiPv) async {
    if (_disposed) throw const AnalysisCancelled();
    _throwIfStopRequested();
    if (multiPv != _multiPv) {
      _process.send('setoption name MultiPV value $multiPv');
      _multiPv = multiPv;
    }
    await _isReady();
    if (_disposed) throw const AnalysisCancelled();
    _throwIfStopRequested();

    final search = _Search(Stopwatch()..start());
    _search = search;
    _process.send('position fen $fen');
    _process.send('go nodes $nodes');
    return search.done.future;
  }

  /// Stops the current search. Its [analyse] future fails with
  /// [AnalysisCancelled].
  /// Between searches, the next search is cancelled instead.
  void stop() {
    final s = _search;
    if (s == null) {
      _stopRequested = true;
      return;
    }
    s.cancelled = true;
    _process.send('stop');
  }

  void _throwIfStopRequested() {
    if (!_stopRequested) return;
    _stopRequested = false;
    throw const AnalysisCancelled();
  }

  /// Stops any search and shuts the engine down.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final s = _search;
    if (s != null && !s.done.isCompleted) {
      s.done.completeError(const AnalysisCancelled());
    }
    _search = null;
    await _sub.cancel();
    await _process.dispose();
  }

  Future<void> _isReady() {
    final c = _ready ??= Completer<void>();
    _process.send('isready');
    return c.future;
  }

  void _onLine(String line) {
    if (line == 'readyok') {
      _ready?.complete();
      _ready = null;
      return;
    }
    final s = _search;
    if (s == null) return;

    final info = parseInfo(line);
    if (info != null) {
      // Keep the latest exact score per line; a bound only if nothing better.
      final prev = s.lines[info.multiPv];
      if (info.isExact || prev == null || !prev.isExact) {
        s.lines[info.multiPv] = info;
      }
      return;
    }

    final best = parseBestMove(line);
    if (best == null) return;
    _search = null;
    if (s.done.isCompleted) return;
    if (s.cancelled) {
      s.done.completeError(const AnalysisCancelled());
      return;
    }
    final keys = s.lines.keys.toList()..sort();
    s.done.complete(
      EngineResult(
        lines: [for (final k in keys) s.lines[k]!],
        bestMove: best == '(none)' ? null : best,
        elapsed: s.clock.elapsed,
      ),
    );
  }
}

class _Search {
  _Search(this.clock);
  final Stopwatch clock;
  final Map<int, UciInfo> lines = {};
  final Completer<EngineResult> done = Completer();
  bool cancelled = false;
}
