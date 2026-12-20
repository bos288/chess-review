/// Converts engine scores into win probability ("expected points", 0..1).
library;

import 'dart:math' as math;

import '../engine/uci_parser.dart';
import 'thresholds.dart';

/// White's expected points for a White-point-of-view [score].
///
/// Centipawns follow Lichess's published logistic curve (clamped to
/// ±[centipawnClamp]); any forced mate counts as 1.0 or 0.0.
double whiteWinProbability(UciScore score, {double slope = winCurveSlope}) {
  final mate = score.mate;
  if (mate != null) {
    // mate 0 never reaches here as a White-POV score: checkmated positions
    // are stored as terminal (see PositionEval.whiteWin).
    return mate > 0 ? 1.0 : 0.0;
  }
  final cp = score.cp!.clamp(-centipawnClamp, centipawnClamp);
  return 1 / (1 + math.exp(-slope * cp));
}

/// White's expected points for a stored position: [terminal] is
/// `checkmate`/`stalemate` or null, [cp]/[mate] are White's point of view.
double storedWhiteWin({
  required String? terminal,
  required int? cp,
  required int? mate,
  required bool whiteToMove,
  double slope = winCurveSlope,
}) {
  if (terminal == 'checkmate') return whiteToMove ? 0.0 : 1.0;
  if (terminal == 'stalemate') return 0.5;
  if (mate != null) return whiteWinProbability(UciScore.mate(mate));
  return whiteWinProbability(UciScore.cp(cp ?? 0), slope: slope);
}
