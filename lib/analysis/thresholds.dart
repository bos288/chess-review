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
