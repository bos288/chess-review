/// Compares our review of each reference game (from its recorded engine
/// output) with chess.com's Game Review, and writes a report to
/// build/calibration/report.md. Runs with the normal test suite and needs
/// no engine. It reports; it doesn't fail on disagreement, since the point
/// is to tune lib/analysis/thresholds.dart against it.
library;

import 'dart:io';

import 'package:chess_review/analysis/classifier.dart';
import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/game_review.dart';
import 'package:chess_review/analysis/openings.dart';
import 'package:chess_review/analysis/thresholds.dart';
import 'package:flutter_test/flutter_test.dart';

import 'reference.dart';

const _labels = MoveLabel.values;

/// Labels that matter most for calibration (CLAUDE.md).
const _key = [
  MoveLabel.inaccuracy,
  MoveLabel.mistake,
  MoveLabel.miss,
  MoveLabel.blunder,
  MoveLabel.great,
  MoveLabel.brilliant,
];

GameReview _review(
  ReferenceGame ref,
  GamePositions g,
  OpeningBook book,
  ReviewTuning t,
) => reviewGame(
  g,
  ref.loadEvals()!,
  book,
  whiteRating: ref.ratings.$1 == 0 ? null : ref.ratings.$1,
  blackRating: ref.ratings.$2 == 0 ? null : ref.ratings.$2,
  tuning: t,
);

/// Candidate tunings scored side by side in build/calibration/sweep.md.
final _candidates = <String, ReviewTuning>{
  'chosen (app default)': ReviewTuning.standard,
  'before calibration': const ReviewTuning(
    slopePerRating: 0,
    greatGap: 0.15,
    greatWindow: (0.10, 0.90),
    greatSkipInCheck: true,
    accuracyHarmonicWeight: 0.5,
  ),
  'fixed curve': const ReviewTuning(slopePerRating: 0),
  'Lichess accuracy': const ReviewTuning(accuracyHarmonicWeight: 0.5),
  'great 0.08': const ReviewTuning(greatGap: 0.08),
  'great 0.12': const ReviewTuning(greatGap: 0.12),
  'brilliant < 0.95': const ReviewTuning(brilliantWinBefore: 0.95),
  'brilliant < 0.98': const ReviewTuning(brilliantWinBefore: 0.98),
  'brilliant < 1.0': const ReviewTuning(brilliantWinBefore: 1.0),
};

void main() {
  test('tuning sweep', () {
    final refs = [
      for (final r in ReferenceGame.all())
        if (r.evalsFile.existsSync()) r,
    ];
    if (refs.isEmpty) return;
    final book = OpeningBook.parse(
      File('assets/openings/openings.tsv').readAsStringSync(),
    );
    final games = [for (final r in refs) (r, GamePositions.fromPgn(r.pgn))];
    const keys = [
      'inaccuracy',
      'mistake',
      'miss',
      'blunder',
      'great',
      'brilliant',
    ];
    final out = StringBuffer(
      '# Tuning sweep\n\n'
      '| Tuning | exact | accuracy MAE | bias | '
      '${keys.map((k) => '$k R/P').join(' | ')} |\n'
      '| --- | ---: | ---: | ---: | ${keys.map((_) => '---:').join(' | ')} |\n',
    );
    for (final MapEntry(key: name, value: t) in _candidates.entries) {
      var n = 0, agree = 0;
      final theirs = <String, int>{},
          ours = <String, int>{},
          both = <String, int>{};
      final diffs = <double>[];
      for (final (ref, g) in games) {
        final r = _review(ref, g, book, t);
        if (r.white.accuracy case final w?) diffs.add(w - ref.whiteAccuracy);
        if (r.black.accuracy case final b?) diffs.add(b - ref.blackAccuracy);
        for (var p = 0; p < ref.moves.length; p++) {
          final a = ref.labels[p], m = r.moves[p]?.label.name;
          if (a == null || m == null) continue;
          n++;
          if (a == m) {
            agree++;
            both[a] = (both[a] ?? 0) + 1;
          }
          theirs[a] = (theirs[a] ?? 0) + 1;
          ours[m] = (ours[m] ?? 0) + 1;
        }
      }
      String pct(int a, int? b) =>
          b == null || b == 0 ? '–' : '${(100 * a / b).round()}';
      final mae =
          diffs.map((d) => d.abs()).reduce((a, b) => a + b) / diffs.length;
      final bias = diffs.reduce((a, b) => a + b) / diffs.length;
      out.writeln(
        '| $name | ${pct(agree, n)}% | ${mae.toStringAsFixed(2)} | '
        '${bias.toStringAsFixed(2)} | '
        '${keys.map((k) => '${pct(both[k] ?? 0, theirs[k])}/${pct(both[k] ?? 0, ours[k])}').join(' | ')} |',
      );
    }
    File('build/calibration/sweep.md')
      ..createSync(recursive: true)
      ..writeAsStringSync(out.toString());
  });

  final refs = [
    for (final r in ReferenceGame.all())
      if (r.evalsFile.existsSync()) r,
  ];

  test('compare with chess.com', () {
    final book = OpeningBook.parse(
      File('assets/openings/openings.tsv').readAsStringSync(),
    );
    final out = StringBuffer('# Calibration report\n\n');
    // confusion[chess.com][ours]
    final confusion = {
      for (final a in _labels) a: {for (final b in _labels) b: 0},
    };
    var compared = 0, agreed = 0;
    // One row per move, for fitting thresholds outside the app.
    final csv = StringBuffer(
      'game,ply,white,rating,theirs,ours,'
      'cp_before,mate_before,term_before,cp_after,mate_after,term_after,'
      'best_played,second_done,second_cp,second_mate,'
      'win_before,win_after\n',
    );
    final accDiffs = <double>[];

    for (final ref in refs) {
      final g = GamePositions.fromPgn(ref.pgn);
      expect(g.plyCount, ref.moves.length, reason: '${ref.name}: moves');
      final review = _review(ref, g, book, ReviewTuning.standard);

      String acc(double? a) => a == null ? '–' : a.toStringAsFixed(1);
      final w = review.white.accuracy, b = review.black.accuracy;
      if (w != null) accDiffs.add(w - ref.whiteAccuracy);
      if (b != null) accDiffs.add(b - ref.blackAccuracy);
      out
        ..writeln('## ${ref.name}\n')
        ..writeln('| Accuracy | chess.com | ours | difference |')
        ..writeln('| --- | ---: | ---: | ---: |')
        ..writeln(
          '| White | ${ref.whiteAccuracy.toStringAsFixed(1)} | ${acc(w)} | '
          '${w == null ? '–' : (w - ref.whiteAccuracy).toStringAsFixed(1)} |',
        )
        ..writeln(
          '| Black | ${ref.blackAccuracy.toStringAsFixed(1)} | ${acc(b)} | '
          '${b == null ? '–' : (b - ref.blackAccuracy).toStringAsFixed(1)} |',
        )
        ..writeln()
        ..writeln(
          'Moves where we differ (loss = drop in the mover\'s win '
          'probability):\n',
        )
        ..writeln('| Move | chess.com | ours | win before | after | loss |')
        ..writeln('| --- | --- | --- | ---: | ---: | ---: |');

      final evals = {for (final e in ref.loadEvals()!) e.ply: e};
      final rating = ref.ratings;
      for (var ply = 0; ply < ref.moves.length; ply++) {
        final theirs = ref.labels[ply];
        final mine = review.moves[ply];
        final b = evals[ply], a = evals[ply + 1];
        if (b != null && a != null) {
          String v(Object? x) => x == null ? '' : '$x';
          csv.writeln(
            [
              ref.name,
              ply,
              ply.isEven,
              ply.isEven ? rating.$1 : rating.$2,
              v(theirs),
              v(mine?.label.name),
              v(b.cp),
              v(b.mate),
              v(b.terminal),
              v(a.cp),
              v(a.mate),
              v(a.terminal),
              b.bestMove == g.moves[ply],
              b.secondDone,
              v(b.secondCp),
              v(b.secondMate),
              v(mine?.winBefore),
              v(mine?.winAfter),
            ].join(','),
          );
        }
        if (theirs == null || mine == null) continue;
        final t = MoveLabel.values.byName(theirs);
        compared++;
        confusion[t]![mine.label] = confusion[t]![mine.label]! + 1;
        if (t == mine.label) {
          agreed++;
          continue;
        }
        final name =
            '${ply ~/ 2 + 1}${ply.isEven ? '.' : '...'} ${ref.moves[ply]}';
        out.writeln(
          '| $name | ${t.name} | ${mine.label.name} | '
          '${mine.winBefore.toStringAsFixed(3)} | '
          '${mine.winAfter.toStringAsFixed(3)} | '
          '${(mine.winBefore - mine.winAfter).toStringAsFixed(3)} |',
        );
      }
      out.writeln();
    }

    out
      ..writeln('## All games\n')
      ..writeln(
        '${refs.length} games, $compared moves compared, '
        '$agreed agree exactly '
        '(${compared == 0 ? 0 : (100 * agreed / compared).toStringAsFixed(1)}%).',
      )
      ..writeln()
      ..writeln(
        'Accuracy difference (ours − chess.com): mean '
        '${_mean(accDiffs).toStringAsFixed(1)}, mean absolute '
        '${_mean(accDiffs.map((d) => d.abs())).toStringAsFixed(1)}.',
      )
      ..writeln()
      ..writeln('| Label | chess.com | ours | both | recall | precision |')
      ..writeln('| --- | ---: | ---: | ---: | ---: | ---: |');
    for (final l in _key) {
      final theirs = confusion[l]!.values.fold(0, (a, b) => a + b);
      final ours = _labels.fold(0, (a, t) => a + confusion[t]![l]!);
      final both = confusion[l]![l]!;
      String pct(int n, int d) => d == 0 ? '–' : '${(100 * n / d).round()}%';
      out.writeln(
        '| ${l.name} | $theirs | $ours | $both | '
        '${pct(both, theirs)} | ${pct(both, ours)} |',
      );
    }
    out
      ..writeln()
      ..writeln('Rows chess.com, columns ours:\n')
      ..writeln(
        '| | ${_labels.map((l) => l.name.substring(0, 4)).join(' | ')} |',
      )
      ..writeln('| --- |${' ---: |' * _labels.length}');
    for (final t in _labels) {
      out.writeln(
        '| ${t.name} | '
        '${_labels.map((m) => confusion[t]![m] == 0 ? '·' : '${confusion[t]![m]}').join(' | ')} |',
      );
    }

    File('build/calibration/moves.csv')
      ..createSync(recursive: true)
      ..writeAsStringSync(csv.toString());
    final file = File('build/calibration/report.md')
      ..createSync(recursive: true)
      ..writeAsStringSync(out.toString());
    // ignore: avoid_print
    print('Calibration report: ${file.path}\n$out');
  }, skip: refs.isEmpty ? 'no recorded reference games' : false);
}

double _mean(Iterable<double> xs) =>
    xs.isEmpty ? 0 : xs.reduce((a, b) => a + b) / xs.length;
