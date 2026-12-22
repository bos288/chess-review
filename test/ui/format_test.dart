import 'package:chess_review/chesscom/models.dart';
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

  test('days', () {
    final now = DateTime(2026, 12, 22, 9);
    expect(formatDay(DateTime(2026, 12, 22, 1), now: now), 'Today');
    expect(formatDay(DateTime(2026, 12, 21, 23), now: now), 'Yesterday');
    expect(formatDay(DateTime(2026, 12, 20, 23), now: now), '20 Dec 2026');
  });

  test('points', () {
    const win = Outcome.win, draw = Outcome.draw, loss = Outcome.loss;
    expect(formatPoints([]), '0');
    expect(formatPoints([draw, loss]), '½');
    expect(formatPoints([win, draw, win]), '2½');
    expect(formatPoints([draw, draw]), '1');
  });

  test('final position and how the game ended', () {
    ChessComGame game(Map<String, Object> extra) => ChessComGame.fromJson({
      'url': 'https://www.chess.com/game/live/1',
      'white': {'username': 'a', 'result': 'win'},
      'black': {'username': 'b', 'result': 'resigned'},
      ...extra,
    });
    expect(game({}).finalFen, isNull);
    expect(game({'fen': '8/8 w - -'}).finalFen, '8/8 w - -');
    expect(
      game({'pgn': '[CurrentPosition "8/5k2 b - -"]\n\n1. e4 1-0'}).finalFen,
      '8/5k2 b - -',
    );
    expect(endReason(game({})), 'Resignation');
    expect(
      endReason(
        game({
          'white': {'username': 'a', 'result': 'stalemate'},
          'black': {'username': 'b', 'result': 'stalemate'},
        }),
      ),
      'Stalemate',
    );
  });
}
