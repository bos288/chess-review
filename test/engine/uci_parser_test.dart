import 'package:chess_review/engine/uci_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseInfo', () {
    test('centipawn line with pv', () {
      final i = parseInfo(
        'info depth 18 seldepth 25 multipv 1 score cp 34 nodes 1000123 '
        'nps 512000 hashfull 120 tbhits 0 time 1953 pv e2e4 e7e5 g1f3',
      )!;
      expect(i.depth, 18);
      expect(i.selDepth, 25);
      expect(i.multiPv, 1);
      expect(i.score, const UciScore.cp(34));
      expect(i.nodes, 1000123);
      expect(i.nps, 512000);
      expect(i.timeMs, 1953);
      expect(i.pv, ['e2e4', 'e7e5', 'g1f3']);
      expect(i.isExact, isTrue);
    });

    test('mate score and second line', () {
      final i = parseInfo('info depth 12 multipv 2 score mate -3 pv h7h6 d8h4')!;
      expect(i.multiPv, 2);
      expect(i.score, const UciScore.mate(-3));
      expect(i.score.isMate, isTrue);
    });

    test('bound', () {
      final i =
          parseInfo('info depth 10 score cp 50 lowerbound nodes 5 pv a2a3')!;
      expect(i.bound, 'lowerbound');
      expect(i.isExact, isFalse);
      expect(i.pv, ['a2a3']);
    });

    test('lines without score or pv are ignored', () {
      expect(parseInfo('info string NNUE evaluation using nn.nnue'), isNull);
      expect(parseInfo('info depth 5 currmove e2e4 currmovenumber 1'), isNull);
      expect(parseInfo('info depth 0 score mate 0'), isNull);
      expect(parseInfo('readyok'), isNull);
    });
  });

  group('parseBestMove', () {
    test('move with ponder', () {
      expect(parseBestMove('bestmove e2e4 ponder e7e5'), 'e2e4');
    });
    test('no legal moves', () {
      expect(parseBestMove('bestmove (none)'), '(none)');
    });
    test('other lines', () {
      expect(parseBestMove('info depth 1'), isNull);
    });
  });

  test('score point of view', () {
    expect(const UciScore.cp(40).forWhite(whiteToMove: false),
        const UciScore.cp(-40));
    expect(const UciScore.mate(2).forWhite(whiteToMove: false),
        const UciScore.mate(-2));
    expect(const UciScore.cp(40).forWhite(whiteToMove: true),
        const UciScore.cp(40));
  });
}
