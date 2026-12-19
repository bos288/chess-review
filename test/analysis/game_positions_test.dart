import 'dart:convert';
import 'dart:io';

import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/win_probability.dart';
import 'package:chess_review/engine/uci_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('scholar\'s mate', () {
    final g = GamePositions.fromPgn(
        '[Event "x"]\n\n1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# 1-0');
    expect(g.plyCount, 7);
    expect(g.fens, hasLength(8));
    expect(g.moves.first, 'e2e4');
    expect(g.moves.last, 'h5f7');
    expect(g.sans.last, 'Qxf7#');
    expect(g.finalPosition.isCheckmate, isTrue);
    expect(GamePositions.whiteToMove(g.fens[0]), isTrue);
    expect(GamePositions.whiteToMove(g.fens[1]), isFalse);
  });

  test('castling is written the way engines write it', () {
    final g = GamePositions.fromPgn(
        '1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. O-O d6 5. d3 Bg4 6. Nc3 Qd7 '
        '7. Be3 O-O-O *');
    expect(g.moves[6], 'e1g1');
    expect(g.moves[13], 'e8c8');
  });

  test('real chess.com PGN with clock comments', () {
    final j = jsonDecode(File('test/fixtures/month_2024_01.json')
        .readAsStringSync()) as Map<String, dynamic>;
    final pgn = ((j['games'] as List).first as Map)['pgn'] as String;
    final g = GamePositions.fromPgn(pgn);
    expect(g.plyCount, greaterThan(10));
    expect(g.fens.length, g.plyCount + 1);
  });

  test('illegal move', () {
    expect(() => GamePositions.fromPgn('1. e4 e4 *'), throwsFormatException);
  });

  group('win probability', () {
    test('even position is 0.5', () {
      expect(whiteWinProbability(const UciScore.cp(0)), 0.5);
    });
    test('symmetric and monotonic', () {
      final p = whiteWinProbability(const UciScore.cp(150));
      expect(p, greaterThan(0.6));
      expect(whiteWinProbability(const UciScore.cp(-150)), closeTo(1 - p, 1e-12));
    });
    test('clamped beyond ±1000', () {
      expect(whiteWinProbability(const UciScore.cp(5000)),
          whiteWinProbability(const UciScore.cp(1000)));
    });
    test('mates', () {
      expect(whiteWinProbability(const UciScore.mate(3)), 1.0);
      expect(whiteWinProbability(const UciScore.mate(-2)), 0.0);
    });
  });
}
