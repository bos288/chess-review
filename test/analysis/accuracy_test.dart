import 'dart:math' as math;

import 'package:chess_review/analysis/accuracy.dart';
import 'package:flutter_test/flutter_test.dart';

double wp(int cp) =>
    accuracyWinPercent(terminal: null, cp: cp, mate: null, whiteToMove: true);

void main() {
  test('win percent on the Lichess scale', () {
    expect(wp(0), 50);
    expect(wp(5000), closeTo(97.5447, 1e-4)); // clamped to 1000 cp
    expect(
        accuracyWinPercent(terminal: null, cp: null, mate: 3, whiteToMove: true),
        closeTo(97.5447, 1e-4));
    expect(
        accuracyWinPercent(
            terminal: null, cp: null, mate: -2, whiteToMove: false),
        closeTo(2.4553, 1e-4));
    // White to move and checkmated: White's worst case.
    expect(
        accuracyWinPercent(
            terminal: 'checkmate', cp: null, mate: null, whiteToMove: true),
        closeTo(2.4553, 1e-4));
    expect(
        accuracyWinPercent(
            terminal: 'stalemate', cp: null, mate: null, whiteToMove: true),
        50);
  });

  test('move accuracy', () {
    expect(moveAccuracy(50, 50), 100);
    expect(moveAccuracy(50, 70), 100);
    expect(moveAccuracy(60, 50), closeTo(64.5798, 1e-4));
    expect(moveAccuracy(100, 0), 0);
  });

  group('game accuracy matches an independent implementation', () {
    // Reference values from a literal Python port of Lichess's list-based
    // windows (List.fill + sliding).
    test('25 positions, window 2', () {
      const cps = [20, 30, 25, 40, 35, -250, -240, -260, -255, -270, -265, //
          500, 480, 490, 470, 1000, 990, 995, 980, 1000, 1000, 990, 985, 1000,
          995];
      final r = gameAccuracy([for (final c in cps) wp(c)]);
      expect(r.white, closeTo(80.97500500424928, 1e-9));
      expect(r.black, closeTo(99.69638311568455, 1e-9));
    });

    final long = [
      for (var i = 0; i < 41; i++)
        (300 * math.sin(i / 3)).round() + (i % 7) * 13 - 40,
    ];
    test('41 positions, window 4', () {
      final r = gameAccuracy([for (final c in long) wp(c)]);
      expect(r.white, closeTo(89.5570872734184, 1e-9));
      expect(r.black, closeTo(84.91462600339085, 1e-9));
    });
    test('Black moving first', () {
      final r =
          gameAccuracy([for (final c in long) wp(c)], whiteMovesFirst: false);
      expect(r.white, closeTo(87.76128323225515, 1e-9));
      expect(r.black, closeTo(86.55169606067246, 1e-9));
    });
  });

  test('a flawless game is 100; no moves, no accuracy', () {
    final r = gameAccuracy([50, 50, 50, 50, 50]);
    expect(r.white, 100);
    expect(r.black, 100);
    final none = gameAccuracy([50]);
    expect(none.white, isNull);
    expect(none.black, isNull);
    // One move: only White has an accuracy.
    final one = gameAccuracy([50, 40]);
    expect(one.white, isNotNull);
    expect(one.black, isNull);
  });
}
