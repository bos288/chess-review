/// Fits every value of [ReviewTuning] to chess.com's labels on the reference
/// games, by coordinate descent, and writes build/calibration/fit.md.
///
/// Objective: exact label agreement, but brilliant, great and blunder must
/// be right when we show them (precision ≥ [precisionTarget]); falling short
/// costs far more than the agreement it buys. Two-fold cross-validation
/// (fit on half the games, score on the other half) shows how much of the
/// gain is real rather than fitted noise.
///
/// Skipped unless FIT=1 (it takes a few minutes). EVALS_DIR reads the engine
/// output from another directory (the deep recordings).
library;

import 'dart:convert';
import 'dart:io';

import 'package:chess_review/analysis/classifier.dart';
import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/game_review.dart';
import 'package:chess_review/analysis/openings.dart';
import 'package:chess_review/analysis/thresholds.dart';
import 'package:chess_review/data/database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'reference.dart';

const precisionTarget = 0.90;
const strict = {MoveLabel.brilliant, MoveLabel.great, MoveLabel.blunder};

class FitGame {
  FitGame(this.ref, this.positions, this.evals);
  final ReferenceGame ref;
  final GamePositions positions;
  final List<PositionEval> evals;
}

class Score {
  int compared = 0, agree = 0;
  final shownBy = <MoveLabel, int>{}, rightBy = <MoveLabel, int>{};
  final theirsBy = <MoveLabel, int>{};

  double get agreement => compared == 0 ? 0 : agree / compared;
  double precision(MoveLabel l) =>
      (shownBy[l] ?? 0) == 0 ? 1 : (rightBy[l] ?? 0) / shownBy[l]!;
  double recall(MoveLabel l) =>
      (theirsBy[l] ?? 0) == 0 ? 1 : (rightBy[l] ?? 0) / theirsBy[l]!;

  /// Agreement, minus a heavy penalty for each strict label shown wrongly
  /// too often.
  double get objective {
    var v = agreement;
    for (final l in strict) {
      final short = precisionTarget - precision(l);
      if (short > 0) v -= 2 * short;
    }
    return v;
  }
}

/// [score] on plain records, for other calibration scripts.
Score scoreRaw(
  List<(ReferenceGame, GamePositions, List<PositionEval>)> data,
  OpeningBook book,
  ReviewTuning t,
) => score([for (final (r, p, e) in data) FitGame(r, p, e)], book, t);

Score score(List<FitGame> games, OpeningBook book, ReviewTuning t) {
  final s = Score();
  for (final g in games) {
    final review = reviewGame(
      g.positions,
      g.evals,
      book,
      whiteRating: g.ref.ratings.$1 == 0 ? null : g.ref.ratings.$1,
      blackRating: g.ref.ratings.$2 == 0 ? null : g.ref.ratings.$2,
      tuning: t,
    );
    for (var m = 0; m < g.ref.labels.length; m++) {
      final theirs = g.ref.labels[m];
      final ours = review.moves[m]?.label;
      if (theirs == null || ours == null) continue;
      final t = MoveLabel.values.byName(theirs);
      s.compared++;
      s.shownBy[ours] = (s.shownBy[ours] ?? 0) + 1;
      s.theirsBy[t] = (s.theirsBy[t] ?? 0) + 1;
      if (t == ours) {
        s.agree++;
        s.rightBy[ours] = (s.rightBy[ours] ?? 0) + 1;
      }
    }
  }
  return s;
}

/// One tunable value: its candidates and how to set it.
class Knob {
  Knob(this.name, this.values, this.set, this.get);
  final String name;
  final List<Object> values;
  final ReviewTuning Function(ReviewTuning, Object) set;
  final Object Function(ReviewTuning) get;
}

List<double> steps(double from, double to, double by) => [
  for (var v = from; v <= to + by / 2; v += by)
    double.parse(v.toStringAsFixed(6)),
];

ReviewTuning copy(
  ReviewTuning t, {
  double? slopeBase,
  double? slopePerRating,
  double? greatGap,
  (double, double)? greatWindow,
  bool? greatSkipInCheck,
  bool? greatSkipHangingCapture,
  double? missOpponentLoss,
  double? missLoss,
  double? missBelowStart,
  double? brilliantWinBefore,
  double? brilliantWinAfter,
  double? bestLoss,
  double? excellentLoss,
  double? goodLoss,
  double? inaccuracyLoss,
  double? mistakeLoss,
  int? blunderMaterial,
}) => ReviewTuning(
  slopeBase: slopeBase ?? t.slopeBase,
  slopePerRating: slopePerRating ?? t.slopePerRating,
  greatGap: greatGap ?? t.greatGap,
  greatWindow: greatWindow ?? t.greatWindow,
  greatSkipInCheck: greatSkipInCheck ?? t.greatSkipInCheck,
  greatSkipHangingCapture: greatSkipHangingCapture ?? t.greatSkipHangingCapture,
  missOpponentLoss: missOpponentLoss ?? t.missOpponentLoss,
  missLoss: missLoss ?? t.missLoss,
  missBelowStart: missBelowStart ?? t.missBelowStart,
  accuracyHarmonicWeight: t.accuracyHarmonicWeight,
  brilliantWinBefore: brilliantWinBefore ?? t.brilliantWinBefore,
  brilliantWinAfter: brilliantWinAfter ?? t.brilliantWinAfter,
  bestLoss: bestLoss ?? t.bestLoss,
  excellentLoss: excellentLoss ?? t.excellentLoss,
  goodLoss: goodLoss ?? t.goodLoss,
  inaccuracyLoss: inaccuracyLoss ?? t.inaccuracyLoss,
  mistakeLoss: mistakeLoss ?? t.mistakeLoss,
  blunderMaterial: blunderMaterial ?? t.blunderMaterial,
);

final knobs = <Knob>[
  Knob(
    'slopeBase',
    steps(0.0010, 0.0045, 0.00025),
    (t, v) => copy(t, slopeBase: v as double),
    (t) => t.slopeBase,
  ),
  Knob(
    'slopePerRating',
    steps(0, 3.0e-6, 0.3e-6),
    (t, v) => copy(t, slopePerRating: v as double),
    (t) => t.slopePerRating,
  ),
  Knob(
    'bestLoss',
    [0.0, 0.001, 0.002, 0.004, 0.007, 0.01],
    (t, v) => copy(t, bestLoss: v as double),
    (t) => t.bestLoss,
  ),
  Knob(
    'excellentLoss',
    steps(0.01, 0.045, 0.005),
    (t, v) => copy(t, excellentLoss: v as double),
    (t) => t.excellentLoss,
  ),
  Knob(
    'goodLoss',
    steps(0.03, 0.09, 0.01),
    (t, v) => copy(t, goodLoss: v as double),
    (t) => t.goodLoss,
  ),
  Knob(
    'inaccuracyLoss',
    steps(0.07, 0.16, 0.01),
    (t, v) => copy(t, inaccuracyLoss: v as double),
    (t) => t.inaccuracyLoss,
  ),
  Knob(
    'mistakeLoss',
    steps(0.14, 0.32, 0.02),
    (t, v) => copy(t, mistakeLoss: v as double),
    (t) => t.mistakeLoss,
  ),
  Knob(
    'blunderMaterial',
    [1, 2, 3],
    (t, v) => copy(t, blunderMaterial: v as int),
    (t) => t.blunderMaterial,
  ),
  Knob(
    'greatGap',
    steps(0.06, 0.30, 0.02),
    (t, v) => copy(t, greatGap: v as double),
    (t) => t.greatGap,
  ),
  Knob(
    'greatWindowLow',
    steps(0.0, 0.20, 0.05),
    (t, v) => copy(t, greatWindow: (v as double, t.greatWindow.$2)),
    (t) => t.greatWindow.$1,
  ),
  Knob(
    'greatWindowHigh',
    steps(0.80, 1.0, 0.05),
    (t, v) => copy(t, greatWindow: (t.greatWindow.$1, v as double)),
    (t) => t.greatWindow.$2,
  ),
  Knob(
    'greatSkipInCheck',
    [true, false],
    (t, v) => copy(t, greatSkipInCheck: v as bool),
    (t) => t.greatSkipInCheck,
  ),
  Knob(
    'greatSkipHangingCapture',
    [true, false],
    (t, v) => copy(t, greatSkipHangingCapture: v as bool),
    (t) => t.greatSkipHangingCapture,
  ),
  Knob(
    'missOpponentLoss',
    steps(0.04, 0.22, 0.02),
    (t, v) => copy(t, missOpponentLoss: v as double),
    (t) => t.missOpponentLoss,
  ),
  Knob(
    'missLoss',
    steps(0.04, 0.22, 0.02),
    (t, v) => copy(t, missLoss: v as double),
    (t) => t.missLoss,
  ),
  Knob(
    'missBelowStart',
    steps(0.0, 0.20, 0.025),
    (t, v) => copy(t, missBelowStart: v as double),
    (t) => t.missBelowStart,
  ),
  Knob(
    'brilliantWinBefore',
    steps(0.80, 1.0, 0.025),
    (t, v) => copy(t, brilliantWinBefore: v as double),
    (t) => t.brilliantWinBefore,
  ),
  Knob(
    'brilliantWinAfter',
    steps(0.2, 0.8, 0.1),
    (t, v) => copy(t, brilliantWinAfter: v as double),
    (t) => t.brilliantWinAfter,
  ),
];

/// Coordinate descent from [start]: each knob in turn takes its best value,
/// until a whole round changes nothing.
ReviewTuning fit(List<FitGame> games, OpeningBook book, ReviewTuning start) {
  var best = start;
  var bestScore = score(games, book, best).objective;
  for (var round = 0; round < 6; round++) {
    var changed = false;
    for (final k in knobs) {
      for (final v in k.values) {
        if (v == k.get(best)) continue;
        final t = k.set(best, v);
        final s = score(games, book, t).objective;
        if (s > bestScore + 1e-9) {
          best = t;
          bestScore = s;
          changed = true;
        }
      }
    }
    if (!changed) break;
  }
  return best;
}

String describe(ReviewTuning t) =>
    [for (final k in knobs) '${k.name}=${k.get(t)}'].join(', ');

String row(String name, Score s) =>
    '| $name | ${(100 * s.agreement).toStringAsFixed(1)}% | '
    '${[for (final l in strict) '${(100 * s.precision(l)).round()}% / ${(100 * s.recall(l)).round()}%'].join(' | ')} |';

void main() {
  test(
    'fit tuning',
    () {
      final dir = Platform.environment['EVALS_DIR'];
      final book = OpeningBook.parse(
        File('assets/openings/openings.tsv').readAsStringSync(),
      );
      final games = <FitGame>[];
      for (final r in ReferenceGame.all()) {
        final f = dir == null ? r.evalsFile : File('$dir/${r.name}.evals.json');
        if (!f.existsSync()) continue;
        final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
        games.add(
          FitGame(r, GamePositions.fromPgn(r.pgn), [
            for (final p in j['positions'] as List)
              PositionEval.fromJson(p as Map<String, dynamic>),
          ]),
        );
      }
      final a = [
        for (final (i, g) in games.indexed)
          if (i.isEven) g,
      ];
      final b = [
        for (final (i, g) in games.indexed)
          if (i.isOdd) g,
      ];

      const base = ReviewTuning.standard;
      final fitA = fit(a, book, base);
      final fitB = fit(b, book, base);
      final fitAll = fit(games, book, base);

      final out = StringBuffer()
        ..writeln(
          '# Tuning fit (${games.length} games, '
          'evals: ${dir ?? 'test/reference'})',
        )
        ..writeln()
        ..writeln(
          'Precision / recall for brilliant, great, blunder. '
          'Precision target $precisionTarget.',
        )
        ..writeln()
        ..writeln('| tuning, scored on | agree | brilliant | great | blunder |')
        ..writeln('| --- | ---: | ---: | ---: | ---: |')
        ..writeln(row('current, all games', score(games, book, base)))
        ..writeln(
          row('fit on all, all games (in-sample)', score(games, book, fitAll)),
        )
        ..writeln(row('current, half B', score(b, book, base)))
        ..writeln(row('fit on half A, half B (held out)', score(b, book, fitA)))
        ..writeln(row('current, half A', score(a, book, base)))
        ..writeln(row('fit on half B, half A (held out)', score(a, book, fitB)))
        ..writeln()
        ..writeln('- current: ${describe(base)}')
        ..writeln('- fit on all: ${describe(fitAll)}')
        ..writeln('- fit on A: ${describe(fitA)}')
        ..writeln('- fit on B: ${describe(fitB)}');
      Directory('build/calibration').createSync(recursive: true);
      File('build/calibration/fit${dir == null ? '' : '_deep'}.md')
          .writeAsStringSync(out.toString());
      stdout.write(out);
    },
    skip: Platform.environment['FIT'] == '1' ? false : 'set FIT=1',
    timeout: Timeout.none,
  );
}
