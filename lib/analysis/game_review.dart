/// Everything the review screen shows, computed from stored engine output
/// each time a game is opened (labels are never stored, so changing a
/// threshold needs no re-analysis).
library;

import '../data/database.dart';
import 'accuracy.dart';
import 'classifier.dart';
import 'game_positions.dart';
import 'openings.dart';
import 'thresholds.dart';

class MoveReview {
  const MoveReview({
    required this.ply,
    required this.white,
    required this.label,
    required this.winBefore,
    required this.winAfter,
    required this.accuracy,
    this.reason,
  });

  /// Why a brilliant or great move got its label, in one or two sentences.
  final String? reason;

  final int ply;

  /// True if White made this move.
  final bool white;
  final MoveLabel label;

  /// The mover's expected points (0..1) before the move, with best play, and
  /// after the move actually played.
  final double winBefore;
  final double winAfter;

  /// Lichess move accuracy, 0..100.
  final double accuracy;
}

class SideSummary {
  const SideSummary({required this.accuracy, required this.counts});

  /// Game accuracy (0..100); null until the side's moves are evaluated.
  final double? accuracy;

  /// How many of the side's moves got each label.
  final Map<MoveLabel, int> counts;

  int count(MoveLabel label) => counts[label] ?? 0;
}

class GameReview {
  const GameReview({
    required this.moves,
    required this.white,
    required this.black,
    required this.opening,
    required this.bookPlies,
  });

  /// One entry per ply; null where the move isn't evaluated yet.
  final List<MoveReview?> moves;
  final SideSummary white;
  final SideSummary black;

  /// The most specific named opening the game followed, if any.
  final Opening? opening;
  final int bookPlies;
}

GameReview reviewGame(
  GamePositions game,
  Iterable<PositionEval> evals,
  OpeningBook book, {
  int? whiteRating,
  int? blackRating,
  ReviewTuning tuning = ReviewTuning.standard,
}) {
  final byPly = {for (final e in evals) e.ply: e};
  final bookPlies = book.bookPlies(game.fens);
  final classifier = MoveClassifier(
    game,
    byPly,
    bookPlies: bookPlies,
    whiteRating: whiteRating,
    blackRating: blackRating,
    tuning: tuning,
  );

  double winPercent(int ply) {
    final e = byPly[ply]!;
    return accuracyWinPercent(
      terminal: e.terminal,
      cp: e.cp,
      mate: e.mate,
      whiteToMove: GamePositions.whiteToMove(game.fens[ply]),
    );
  }

  final moves = <MoveReview?>[];
  for (var ply = 0; ply < game.plyCount; ply++) {
    final label = classifier.classify(ply);
    if (label == null ||
        !byPly.containsKey(ply) ||
        !byPly.containsKey(ply + 1)) {
      moves.add(null);
      continue;
    }
    final white = GamePositions.whiteToMove(game.fens[ply]);
    double mover(double whitePercent) =>
        white ? whitePercent : 100 - whitePercent;
    moves.add(
      MoveReview(
        ply: ply,
        white: white,
        label: label,
        winBefore: classifier.moverWin(ply, ply),
        winAfter: classifier.moverWin(ply, ply + 1),
        accuracy: moveAccuracy(
          mover(winPercent(ply)),
          mover(winPercent(ply + 1)),
        ),
        reason: classifier.reason(ply, label),
      ),
    );
  }

  // Game accuracy over the evaluated stretch from the start.
  var evaluated = 0;
  while (byPly.containsKey(evaluated)) {
    evaluated++;
  }
  final acc = gameAccuracy(
    [for (var p = 0; p < evaluated && p <= game.plyCount; p++) winPercent(p)],
    whiteMovesFirst:
        game.fens.isNotEmpty && GamePositions.whiteToMove(game.fens[0]),
    harmonicWeight: tuning.accuracyHarmonicWeight,
  );

  Map<MoveLabel, int> counts(bool white) {
    final c = <MoveLabel, int>{};
    for (final m in moves) {
      if (m != null && m.white == white) c[m.label] = (c[m.label] ?? 0) + 1;
    }
    return c;
  }

  return GameReview(
    moves: moves,
    white: SideSummary(accuracy: acc.white, counts: counts(true)),
    black: SideSummary(accuracy: acc.black, counts: counts(false)),
    opening: book.openingOf(game.fens),
    bookPlies: bookPlies,
  );
}
