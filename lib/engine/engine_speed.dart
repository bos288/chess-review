/// How fast this phone searches, for the time estimates in Settings.
library;

import 'engine_config.dart';
import 'uci_engine.dart';

/// Passes searches through to [_engine] and adds up what they took.
class SpeedMeter implements PositionEvaluator {
  SpeedMeter(this._engine);

  final PositionEvaluator _engine;
  int _nodes = 0;
  Duration _elapsed = Duration.zero;

  /// Too little searching says more about start-up than about speed.
  static const _minimum = Duration(milliseconds: 500);

  @override
  Future<EngineResult> analyse(
    String fen, {
    required int nodes,
    int multiPv = 1,
  }) async {
    final r = await _engine.analyse(fen, nodes: nodes, multiPv: multiPv);
    _nodes += r.nodes;
    _elapsed += r.elapsed;
    return r;
  }

  /// Average over every search so far; null until there is enough to tell.
  int? get nodesPerSecond => _nodes == 0 || _elapsed < _minimum
      ? null
      : _nodes * Duration.microsecondsPerSecond ~/ _elapsed.inMicroseconds;
}

/// An opening, a middlegame and an endgame: speed differs between them.
const _samples = [
  'r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3',
  'r2q1rk1/pp2bppp/2n1bn2/3p4/3P4/2NB1N2/PP3PPP/R1BQ1RK1 w - - 0 11',
  '8/5pk1/4p1p1/3pP2p/3P1P1P/1r4P1/4RK2/8 w - - 0 40',
];

/// A short test, for a phone that hasn't analysed a game yet. Null if it
/// was over too quickly to say.
Future<int?> measureSpeed(PositionEvaluator engine) async {
  final meter = SpeedMeter(engine);
  for (final fen in _samples) {
    await meter.analyse(fen, nodes: EngineDepth.fast.nodes);
  }
  return meter.nodesPerSecond;
}
