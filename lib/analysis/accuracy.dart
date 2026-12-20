/// Move and game accuracy with Lichess's published method
/// (https://lichess.org/page/accuracy), reimplemented here; no Lichess code
/// is copied (lila is AGPL). The constants are the ones Lichess publishes.
library;

import 'dart:math' as math;

import 'thresholds.dart';

/// White's win percentage (0..100) on Lichess's scale: the same logistic
/// curve as `whiteWinProbability`, but a forced mate counts as ±1000 cp
/// (97.5%), not 100%, and checkmate the same way.
double accuracyWinPercent({
  required String? terminal,
  required int? cp,
  required int? mate,
  required bool whiteToMove,
}) {
  final double c;
  if (terminal == 'checkmate') {
    c = whiteToMove ? -centipawnClamp.toDouble() : centipawnClamp.toDouble();
  } else if (terminal == 'stalemate') {
    c = 0;
  } else if (mate != null) {
    c = mate > 0 ? centipawnClamp.toDouble() : -centipawnClamp.toDouble();
  } else {
    c = (cp ?? 0).clamp(-centipawnClamp, centipawnClamp).toDouble();
  }
  return 100 / (1 + math.exp(-winCurveSlope * c));
}

/// Accuracy (0..100) of one move that took the mover's win percentage from
/// [before] to [after].
double moveAccuracy(double before, double after) {
  if (after >= before) return 100;
  final drop = before - after;
  final raw =
      103.1668100711649 * math.exp(-0.04354415386753951 * drop) -
      3.166924740191411;
  return (raw + 1).clamp(0, 100).toDouble(); // +1: imperfect-analysis bonus
}

/// Each side's game accuracy from White's win percentages at every position,
/// start included (`whiteWinPercents[i]` is before move `i`). Null for a side
/// that made no move.
///
/// The average of two means of the side's move accuracies: one weighted by
/// how volatile the game was around each move (so moves in sharp positions
/// count more), and the harmonic mean (so a few very bad moves pull it down).
({double? white, double? black}) gameAccuracy(
  List<double> whiteWinPercents, {
  bool whiteMovesFirst = true,
  double harmonicWeight = 0.5,
}) {
  final n = whiteWinPercents.length;
  if (n < 2) return (white: null, black: null);
  final moves = n - 1;

  // Window size scales with game length; the first moves reuse the first
  // window so every move gets one, ending at the position after the move.
  final window = (moves ~/ 10).clamp(2, 8);
  final weights = <double>[
    for (var i = 0; i < moves; i++)
      _stdDev(
        whiteWinPercents.sublist(
          math.max(0, i + 2 - window),
          math.max(window, i + 2),
        ),
      ).clamp(0.5, 12.0).toDouble(),
  ];

  final acc = <bool, List<(double, double)>>{true: [], false: []};
  for (var i = 0; i < moves; i++) {
    final white = i.isEven == whiteMovesFirst;
    final before = whiteWinPercents[i], after = whiteWinPercents[i + 1];
    final a = white
        ? moveAccuracy(before, after)
        : moveAccuracy(100 - before, 100 - after);
    acc[white]!.add((a, weights[i]));
  }

  double? side(List<(double, double)> xs) {
    if (xs.isEmpty) return null;
    var sum = 0.0, weightSum = 0.0, inverse = 0.0;
    for (final (a, w) in xs) {
      sum += a * w;
      weightSum += w;
      inverse += 1 / math.max(1, a);
    }
    final weighted = sum / weightSum;
    final harmonic = xs.length / inverse;
    return weighted * (1 - harmonicWeight) + harmonic * harmonicWeight;
  }

  return (white: side(acc[true]!), black: side(acc[false]!));
}

/// Population standard deviation.
double _stdDev(List<double> xs) {
  final mean = xs.reduce((a, b) => a + b) / xs.length;
  var s = 0.0;
  for (final x in xs) {
    s += (x - mean) * (x - mean);
  }
  return math.sqrt(s / xs.length);
}
