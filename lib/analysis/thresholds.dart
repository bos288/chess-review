/// Every tunable constant used by analysis and classification, in one place.
/// Values in "expected points" are win probabilities in 0..1 (a draw = 0.5).
///
/// Sources: chess.com's published expected-points thresholds (CLAUDE.md);
/// the rest were tuned against 28 reference games with chess.com's labels
/// (M9, `test/calibration/`; build/calibration/sweep.md compares tunings).
library;

// ---- Win probability ----

/// Logistic slope applied to centipawns: Lichess's published curve. Used for
/// accuracy, the eval graph and picking pass-2 positions.
const winCurveSlope = 0.00368208;

/// Classification uses a curve that steepens with the mover's rating: slope
/// = base + perRating × rating. A one-pawn slip is minor between beginners
/// and serious between masters, and chess.com's labels follow that (fitted
/// on the reference games; it beats the fixed curve in every rating band).
const ratedSlopeBase = 0.0025;
const ratedSlopePerRating = 1.2e-6;

/// Centipawn scores are clamped to ±this before conversion.
const centipawnClamp = 1000;

// ---- Pass 2 (MultiPV 2) candidate positions ----

/// Only positions where the mover's win probability is inside this range get
/// pass 2: outside it the game is already decided.
/// 0.05–0.95 finds most of chess.com's great moves (many are played in
/// clearly better positions) for about 30% more engine time than pass 1;
/// 0.10–0.90 cost 22% but missed a sixth of them.
const secondPassMinWin = 0.05;
const secondPassMaxWin = 0.95;

// ---- Move labels: expected points lost (chess.com's published table) ----
//
// The engine's own choice is "best". Any other move is graded by how much
// win probability it gives away compared with the best move:
//   excellent ≤ 0.02 < good ≤ 0.05 < inaccuracy ≤ 0.10 < mistake ≤ 0.28 < blunder
// chess.com publishes 0.20 as the blunder line; 0.28 makes our blunders
// right 92% of the time on the reference games (83% at 0.20), at the cost
// of calling a third of chess.com's blunders mistakes. A wrong "blunder"
// hurts more than a missed one.

/// A different move losing at most this much is also "best": chess.com's
/// engine, at its own depth, often ranks such near-equal moves first.
const bestMaxLoss = 0.0;

const excellentMaxLoss = 0.02;
const goodMaxLoss = 0.05;
const inaccuracyMaxLoss = 0.10;
const mistakeMaxLoss = 0.28;

/// When the mover keeps a forced mate, moves are graded by how many moves
/// longer the mate becomes instead (WintrChess's mate rules): up to this many
/// is excellent, ...
const mateDelayExcellent = 2;

/// ... up to this many good, beyond that an inaccuracy.
const mateDelayGood = 7;

// ---- Blunder: must lose material or allow mate (chess.com's rule) ----

/// Plies of the engine's main line after the move that are played out to see
/// whether the move loses material.
const blunderLookaheadPlies = 8;

/// Material (in pawns) a blunder must lose along that line, unless it allows
/// a forced mate. A big drop without it is called a mistake instead.
const blunderMinMaterialLoss = 1;

// ---- Great: the only good move ----

/// The best move is "great" when the best alternative to it (pass 2) loses at
/// least this much (WintrChess: 0.10). On all 147 reference games, 0.15
/// without captures is right 73% of the time and finds 34% of chess.com's;
/// 0.20 with captures was right 67% and found 32%. On the 17 games kept out of
/// the tuning the two did equally well (72%). The second-best move is the least
/// stable number an engine gives, so no gap makes great fully reliable.
const greatMinGap = 0.15;

/// Whether a move that answers a check can be great. chess.com does call
/// only-moves out of check great.
const greatWhenInCheck = true;

/// Game accuracy blends the volatility-weighted mean with the harmonic mean;
/// Lichess weighs them equally (0.5), which on the reference games reads
/// 3.7 points below chess.com. 0.1 has no bias and halves the worst errors.
const gameAccuracyHarmonicWeight = 0.1;

// ---- Brilliant: a sound sacrifice ----

/// The move must be the engine's own choice and offer the piece that moved,
/// or the queen. Other pieces left hanging are mostly not what chess.com means
/// (147 reference games: right 11 times in 34 when any piece counted, 15 in 26
/// with this; but only 4 in 11 on the 17 games kept out of the tuning). There is no "already winning" limit: most of chess.com's
/// brilliants are played in winning positions.
const brilliantOnlyMovedOrQueen = true;

/// The most win probability it may lose (searches differ a little) ...
const brilliantMaxLoss = excellentMaxLoss;

/// ... and the player must be at least equal afterwards.
const brilliantMinWinAfter = 0.50;

// ---- Miss: failing to punish the opponent's mistake ----

/// The opponent's previous move lost at least this much ...
const missMinOpponentLoss = 0.10;

/// ... and the player's reply gives at least this much back ...
const missMinLoss = 0.10;

/// ... without ending up more than this below where the player stood before
/// the opponent's mistake (worse than that is an ordinary mistake/blunder).
const missMaxBelowStart = 0.05;

// ---- Tuning set (M9 calibration) ----

/// Everything the calibration tunes, in one value so the comparison against
/// chess.com can try alternatives. The app uses [ReviewTuning.standard].
class ReviewTuning {
  const ReviewTuning({
    this.slopeBase = ratedSlopeBase,
    this.slopePerRating = ratedSlopePerRating,
    this.greatGap = greatMinGap,
    this.greatWindow = (secondPassMinWin, secondPassMaxWin),
    this.greatSkipInCheck = !greatWhenInCheck,
    this.greatSkipCaptures = true,
    this.missOpponentLoss = missMinOpponentLoss,
    this.missLoss = missMinLoss,
    this.missBelowStart = missMaxBelowStart,
    this.accuracyHarmonicWeight = gameAccuracyHarmonicWeight,
    this.brilliantStrict = brilliantOnlyMovedOrQueen,
    this.bestLoss = bestMaxLoss,
    this.excellentLoss = excellentMaxLoss,
    this.goodLoss = goodMaxLoss,
    this.inaccuracyLoss = inaccuracyMaxLoss,
    this.mistakeLoss = mistakeMaxLoss,
    this.blunderMaterial = blunderMinMaterialLoss,
    this.brilliantWinAfter = brilliantMinWinAfter,
    this.brilliantLoss = brilliantMaxLoss,
  });

  /// Upper bounds of each label's loss band (see the table above).
  final double excellentLoss;
  final double goodLoss;
  final double inaccuracyLoss;
  final double mistakeLoss;

  /// Pawns a blunder must lose (or allow mate); otherwise it's a mistake.
  final int blunderMaterial;

  /// Brilliant: the mover's win probability after the move is at least this.
  final double brilliantWinAfter;

  /// Brilliant: the move loses at most this much.
  final double brilliantLoss;

  /// A move losing at most this much counts as best, like the engine's own.
  final double bestLoss;

  /// Brilliant: only the engine's own move, offering the moved piece or the
  /// queen. False takes any sacrifice (the game finder).
  final bool brilliantStrict;

  static const standard = ReviewTuning();

  /// Win-probability curve for classification: slope = [slopeBase] +
  /// [slopePerRating] × the mover's rating (a pawn is worth more between
  /// stronger players). Without a rating, Lichess's [winCurveSlope].
  final double slopeBase;
  final double slopePerRating;

  /// Great: the best alternative loses at least this much ...
  final double greatGap;

  /// ... in positions where the mover's win probability is in this range
  /// (pass 2 is only run there) ...
  final (double, double) greatWindow;

  /// ... and the move doesn't answer a check / capture anything.
  final bool greatSkipInCheck;
  final bool greatSkipCaptures;

  final double missOpponentLoss;
  final double missLoss;
  final double missBelowStart;

  /// Game accuracy = weighted mean × (1 − w) + harmonic mean × w. Lichess
  /// uses 0.5.
  final double accuracyHarmonicWeight;

  /// The curve's slope for a mover rated [rating].
  double slopeFor(int? rating) => rating == null || slopePerRating == 0
      ? winCurveSlope
      : slopeBase + slopePerRating * rating.clamp(100, 3200);
}
