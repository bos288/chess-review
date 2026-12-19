/// Every tunable constant used by analysis and classification, in one place.
/// Values in "expected points" are win probabilities in 0..1 (a draw = 0.5).
///
/// Sources: chess.com's published expected-points thresholds (CLAUDE.md);
/// the rest are starting points to be tuned against reference games (M9).
library;

// ---- Win probability (Lichess's published curve) ----

/// Logistic slope applied to centipawns.
const winCurveSlope = 0.00368208;

/// Centipawn scores are clamped to ±this before conversion.
const centipawnClamp = 1000;

// ---- Pass 2 (MultiPV 2) candidate positions ----

/// Only positions where the mover's win probability is inside this range get
/// pass 2: outside it the game is already decided.
const secondPassMinWin = 0.10;
const secondPassMaxWin = 0.90;

// ---- Move labels: expected points lost (chess.com's published table) ----
//
// The engine's own choice is "best". Any other move is graded by how much
// win probability it gives away compared with the best move:
//   excellent ≤ 0.02 < good ≤ 0.05 < inaccuracy ≤ 0.10 < mistake ≤ 0.20 < blunder

const excellentMaxLoss = 0.02;
const goodMaxLoss = 0.05;
const inaccuracyMaxLoss = 0.10;
const mistakeMaxLoss = 0.20;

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
/// least this much.
const greatMinGap = 0.15;

// ---- Brilliant: a sound sacrifice ----

/// The move must be best or excellent ...
const brilliantMaxLoss = excellentMaxLoss;

/// ... played while not already completely winning ...
const brilliantMaxWinBefore = 0.90;

/// ... and leave the player at least equal.
const brilliantMinWinAfter = 0.50;

// ---- Miss: failing to punish the opponent's mistake ----

/// The opponent's previous move lost at least this much ...
const missMinOpponentLoss = 0.10;

/// ... and the player's reply gives at least this much back ...
const missMinLoss = 0.10;

/// ... without ending up more than this below where the player stood before
/// the opponent's mistake (worse than that is an ordinary mistake/blunder).
const missMaxBelowStart = 0.05;
