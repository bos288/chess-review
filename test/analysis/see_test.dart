import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/see.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

Board board(String fen) => Setup.parseFen(fen).board;

void main() {
  group('see', () {
    test('pawn takes a knight defended by a pawn: wins 2', () {
      final b = board('6k1/8/4p3/3n4/4P3/8/8/6K1 w - - 0 1');
      expect(see(b, Square.d5, Side.white), 2);
    });

    test('rook takes a pawn defended by a pawn: loses 4', () {
      final b = board('6k1/8/4p3/3p4/8/8/8/3R2K1 w - - 0 1');
      expect(see(b, Square.d5, Side.white), -4);
    });

    test('doubled rooks win a knight defended once (x-ray)', () {
      final b = board('3r2k1/8/8/3n4/8/8/3R4/3R2K1 w - - 0 1');
      expect(see(b, Square.d5, Side.white), 3);
    });

    test('the king never captures into a defended square', () {
      final b = board('6k1/8/2p5/3n4/4K3/8/8/8 w - - 0 1');
      expect(see(b, Square.d5, Side.white), lessThan(0));
    });

    test('no attacker or no piece: 0', () {
      final b = board('6k1/8/8/3n4/8/8/8/6K1 w - - 0 1');
      expect(see(b, Square.d5, Side.white), 0);
      expect(see(b, Square.e5, Side.white), 0);
    });
  });

  test('material balance', () {
    expect(materialBalance(Chess.initial.board, Side.white), 0);
    final b = board('r1bqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKB1R w KQkq - 0 1');
    expect(materialBalance(b, Side.white), 0); // a knight each missing
    final c = board('rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKB1R w KQkq - 0 1');
    expect(materialBalance(c, Side.white), -3);
    expect(materialBalance(c, Side.black), 3);
  });

  test('unsafe pieces after the Legall sacrifice 5.Nxe5', () {
    final g = GamePositions.fromPgn(
      '1. e4 e5 2. Nf3 d6 3. Bc4 Bg4 4. Nc3 g6 5. Nxe5 *',
    );
    final before = Setup.parseFen(g.fens[8]).board;
    final after = Setup.parseFen(g.fens[9]).board;
    expect(unsafePieces(before, Side.white), isEmpty);
    // The queen (Bxd1) and the knight (dxe5) can both be taken at a profit.
    expect(
      unsafePieces(after, Side.white),
      unorderedEquals([Square.d1, Square.e5]),
    );
    // Counting the pawn the knight took, the knight alone isn't a loss.
    expect(unsafePieces(after, Side.white, margin: 3), [Square.d1]);
  });

  group('missingPieces', () {
    Board board(String fen) => Setup.parseFen(fen).board;

    test('nothing is missing at the start', () {
      final b = board(kInitialFEN);
      expect(missingPieces(b, Side.white).values.every((n) => n == 0), true);
    });

    test('counts captured pieces by kind', () {
      // White has lost a pawn and a knight; Black a bishop.
      final b = board(
        'rnbqk1nr/pppppppp/8/8/8/8/PPPPPPP1/R1BQKBNR w KQkq - 0 1',
      );
      expect(missingPieces(b, Side.white), {
        Role.pawn: 1,
        Role.knight: 1,
        Role.bishop: 0,
        Role.rook: 0,
        Role.queen: 0,
      });
      expect(missingPieces(b, Side.black)[Role.bishop], 1);
    });

    test('a promoted pawn is not counted as captured', () {
      // White promoted the a-pawn to a second queen: no pawn was taken.
      final b = board('Q3k3/1ppppppp/8/8/8/8/1PPPPPPP/RNBQKBNR w KQ - 0 1');
      expect(missingPieces(b, Side.white)[Role.pawn], 0);
      expect(missingPieces(b, Side.white)[Role.queen], 0);
      expect(missingPieces(b, Side.black)[Role.pawn], 1);
    });
  });
}
