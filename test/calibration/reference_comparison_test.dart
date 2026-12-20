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

void main() {
  final refs = [
    for (final r in ReferenceGame.all())
      if (r.evalsFile.existsSync()) r,
  ];

  test('compare with chess.com', () {
    final book = OpeningBook.parse(
        File('assets/openings/openings.tsv').readAsStringSync());
    final out = StringBuffer('# Calibration report\n\n');
    // confusion[chess.com][ours]
    final confusion = {
      for (final a in _labels) a: {for (final b in _labels) b: 0},
    };
    var compared = 0, agreed = 0;
    final accDiffs = <double>[];

    for (final ref in refs) {
      final g = GamePositions.fromPgn(ref.pgn);
      expect(g.plyCount, ref.moves.length, reason: '${ref.name}: moves');
      final review = reviewGame(g, ref.loadEvals()!, book);

      String acc(double? a) => a == null ? '–' : a.toStringAsFixed(1);
      final w = review.white.accuracy, b = review.black.accuracy;
      if (w != null) accDiffs.add(w - ref.whiteAccuracy);
      if (b != null) accDiffs.add(b - ref.blackAccuracy);
      out
        ..writeln('## ${ref.name}\n')
        ..writeln('| Accuracy | chess.com | ours | difference |')
        ..writeln('| --- | ---: | ---: | ---: |')
        ..writeln('| White | ${ref.whiteAccuracy.toStringAsFixed(1)} | ${acc(w)} | '
            '${w == null ? '–' : (w - ref.whiteAccuracy).toStringAsFixed(1)} |')
        ..writeln('| Black | ${ref.blackAccuracy.toStringAsFixed(1)} | ${acc(b)} | '
            '${b == null ? '–' : (b - ref.blackAccuracy).toStringAsFixed(1)} |')
        ..writeln()
        ..writeln('Moves where we differ (loss = drop in the mover\'s win '
            'probability):\n')
        ..writeln('| Move | chess.com | ours | win before | after | loss |')
        ..writeln('| --- | --- | --- | ---: | ---: | ---: |');

      for (var ply = 0; ply < ref.moves.length; ply++) {
        final theirs = ref.labels[ply];
        final mine = review.moves[ply];
        if (theirs == null || mine == null) continue;
        final t = MoveLabel.values.byName(theirs);
        compared++;
        confusion[t]![mine.label] = confusion[t]![mine.label]! + 1;
        if (t == mine.label) {
          agreed++;
          continue;
        }
        final name = '${ply ~/ 2 + 1}${ply.isEven ? '.' : '...'} ${ref.moves[ply]}';
        out.writeln('| $name | ${t.name} | ${mine.label.name} | '
            '${mine.winBefore.toStringAsFixed(3)} | '
            '${mine.winAfter.toStringAsFixed(3)} | '
            '${(mine.winBefore - mine.winAfter).toStringAsFixed(3)} |');
      }
      out.writeln();
    }

    out
      ..writeln('## All games\n')
      ..writeln('${refs.length} games, $compared moves compared, '
          '$agreed agree exactly '
          '(${compared == 0 ? 0 : (100 * agreed / compared).toStringAsFixed(1)}%).')
      ..writeln()
      ..writeln('Accuracy difference (ours − chess.com): mean '
          '${_mean(accDiffs).toStringAsFixed(1)}, mean absolute '
          '${_mean(accDiffs.map((d) => d.abs())).toStringAsFixed(1)}.')
      ..writeln()
      ..writeln('| Label | chess.com | ours | both | recall | precision |')
      ..writeln('| --- | ---: | ---: | ---: | ---: | ---: |');
    for (final l in _key) {
      final theirs = confusion[l]!.values.fold(0, (a, b) => a + b);
      final ours = _labels.fold(0, (a, t) => a + confusion[t]![l]!);
      final both = confusion[l]![l]!;
      String pct(int n, int d) => d == 0 ? '–' : '${(100 * n / d).round()}%';
      out.writeln('| ${l.name} | $theirs | $ours | $both | '
          '${pct(both, theirs)} | ${pct(both, ours)} |');
    }
    out
      ..writeln()
      ..writeln('Rows chess.com, columns ours:\n')
      ..writeln('| | ${_labels.map((l) => l.name.substring(0, 4)).join(' | ')} |')
      ..writeln('| --- |${' ---: |' * _labels.length}');
    for (final t in _labels) {
      out.writeln('| ${t.name} | '
          '${_labels.map((m) => confusion[t]![m] == 0 ? '·' : '${confusion[t]![m]}').join(' | ')} |');
    }

    final file = File('build/calibration/report.md')
      ..createSync(recursive: true)
      ..writeAsStringSync(out.toString());
    // ignore: avoid_print
    print('Calibration report: ${file.path}\n$out');
  }, skip: refs.isEmpty ? 'no recorded reference games' : false);
}

double _mean(Iterable<double> xs) =>
    xs.isEmpty ? 0 : xs.reduce((a, b) => a + b) / xs.length;
