import 'package:chess_review/ui/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('time controls', () {
    expect(formatTimeControl('180'), '3 min');
    expect(formatTimeControl('180+2'), '3+2');
    expect(formatTimeControl('600+5'), '10+5');
    expect(formatTimeControl('30'), '30 s');
    expect(formatTimeControl('1/86400'), '1 day');
    expect(formatTimeControl('1/259200'), '3 days');
  });

  test('evaluations', () {
    expect(formatEval(cp: 125, whiteToMove: true), '+1.25');
    expect(formatEval(cp: -40, whiteToMove: false), '-0.40');
    expect(formatEval(cp: 0, whiteToMove: true), '+0.00');
    expect(formatEval(mate: 3, whiteToMove: true), 'M3');
    expect(formatEval(mate: -2, whiteToMove: true), '-M2');
    expect(formatEval(terminal: 'checkmate', whiteToMove: false), '1-0');
    expect(formatEval(terminal: 'checkmate', whiteToMove: true), '0-1');
    expect(formatEval(terminal: 'stalemate', whiteToMove: true), '½-½');
  });

  test('durations', () {
    expect(formatDuration(const Duration(seconds: 40)), '40 s');
    expect(formatDuration(const Duration(seconds: 125)), '2 min 5 s');
  });
}
