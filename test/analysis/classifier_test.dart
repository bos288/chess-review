import 'dart:io';

import 'package:chess_review/analysis/classifier.dart';
import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/game_review.dart';
import 'package:chess_review/analysis/openings.dart';
import 'package:chess_review/data/database.dart';
import 'package:flutter_test/flutter_test.dart';

/// A stored position: scores are White's point of view, like the database.
PositionEval ev(
  int ply, {
  int? cp,
  int? mate,
  String? best,
  String pv = '',
  String? terminal,
  String? secondMove,
  int? secondCp,
  int? secondMate,
}) =>
    PositionEval(
      gameId: 'g',
      ply: ply,
      terminal: terminal,
      cp: cp,
      mate: mate,
      bestMove: best,
      pv: pv,
      depth: 18,
      nodes: 1000,
      secondDone: secondMove != null,
      secondMove: secondMove,
      secondCp: secondCp,
      secondMate: secondMate,
    );

MoveLabel? label(String pgn, List<PositionEval> evals, int ply,
    {OpeningBook? book}) {
  final g = GamePositions.fromPgn(pgn);
  return MoveClassifier(g, {for (final e in evals) e.ply: e},
          bookPlies: (book ?? OpeningBook.empty).bookPlies(g.fens))
      .classify(ply);
}

void main() {
  group('graded by expected points lost', () {
    // 1.e4 from +0.30 (White's win 0.528); the engine preferred 1.d4.
    MoveLabel? after(int cp) => label('1. e4 *',
        [ev(0, cp: 30, best: 'd2d4'), ev(1, cp: cp, pv: 'g8f6 g1f3')], 0);

    test('the engine\'s move is best', () {
      expect(
          label('1. e4 *', [ev(0, cp: 30, best: 'e2e4'), ev(1, cp: 10)], 0),
          MoveLabel.best);
    });
    test('excellent ≤ 0.02', () => expect(after(25), MoveLabel.excellent));
    test('good ≤ 0.05', () => expect(after(0), MoveLabel.good));
    test('inaccuracy ≤ 0.10', () => expect(after(-30), MoveLabel.inaccuracy));
    test('mistake ≤ 0.28', () => expect(after(-100), MoveLabel.mistake));
    test('a big drop that loses no material is a mistake, not a blunder', () {
      expect(after(-300), MoveLabel.mistake);
    });
    test('not evaluated yet', () {
      expect(label('1. e4 *', [ev(0, cp: 30, best: 'e2e4')], 0), isNull);
    });
  });

  group('blunder', () {
    const hang = '1. e4 e5 2. Ba6 *';
    final before = [ev(0, cp: 30), ev(1, cp: 30), ev(2, cp: 30, best: 'g1f3')];

    test('hanging a piece (seen along the engine line)', () {
      expect(label(hang, [...before, ev(3, cp: -500, pv: 'b7a6 g1f3')], 2),
          MoveLabel.blunder);
    });
    test('hanging a piece (no line: exchange on the square)', () {
      expect(label(hang, [...before, ev(3, cp: -500)], 2), MoveLabel.blunder);
    });
    test('allowing a forced mate', () {
      expect(
          label('1. f3 e5 2. g4 *', [
            ev(2, cp: -50, best: 'e2e4'),
            ev(3, mate: -1, best: 'd8h4', pv: 'd8h4'),
          ], 2),
          MoveLabel.blunder);
    });
    test('stalemating instead of mating', () {
      expect(
          label('[SetUp "1"]\n[FEN "k7/8/1K6/8/8/8/8/2Q5 w - - 0 1"]\n\n1. Qc7 *',
              [ev(0, mate: 1, best: 'c1c8'), ev(1, terminal: 'stalemate')], 0),
          MoveLabel.blunder);
    });
  });

  group('mate kept', () {
    MoveLabel? slower(int mateAfter) => label('1. e4 *',
        [ev(0, mate: 3, best: 'd2d4'), ev(1, mate: mateAfter)], 0);
    test('as fast is best', () => expect(slower(2), MoveLabel.best));
    test('two moves slower is excellent',
        () => expect(slower(4), MoveLabel.excellent));
    test('seven moves slower is good', () => expect(slower(9), MoveLabel.good));
    test('more is an inaccuracy',
        () => expect(slower(10), MoveLabel.inaccuracy));
  });

  test('delivering mate is best', () {
    expect(
        label('1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# *', [
          ev(6, mate: 1, best: 'c4f7'),
          ev(7, terminal: 'checkmate'),
        ], 6),
        MoveLabel.best);
  });

  group('great', () {
    const ruy = '1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 *';
    MoveLabel? withSecond(int? secondCp) => label(
        ruy,
        [
          ev(4, cp: 30, best: 'f1b5', secondMove: secondCp == null ? null : 'd2d4',
              secondCp: secondCp),
          ev(5, cp: 30),
        ],
        4);

    test('the only good move', () => expect(withSecond(-200), MoveLabel.great));
    test('alternatives nearly as good',
        () => expect(withSecond(0), MoveLabel.best));
    test('no second pass', () => expect(withSecond(null), MoveLabel.best));
    test('names the next best move and what it would cost', () {
      final c = MoveClassifier(
          GamePositions.fromPgn(ruy),
          {
            4: ev(4, cp: 30, best: 'f1b5', secondMove: 'd2d4', secondCp: -200),
            5: ev(5, cp: 30),
          },
          bookPlies: 0);
      final l = c.classify(4)!;
      expect(l, MoveLabel.great);
      expect(c.reason(4, l),
          'The only good move. The next best, d4, would have dropped your '
          'winning chances from 53% to 32%.');
    });
    test('a capture is never great', () {
      expect(
          label('1. e4 e5 2. Ba6 bxa6 *', [
            ev(2, cp: 30),
            ev(3, cp: -300, best: 'b7a6', secondMove: 'g8f6', secondCp: 30),
            ev(4, cp: -300),
          ], 3),
          MoveLabel.best);
    });
  });

  group('brilliant', () {
    const legall = '1. e4 e5 2. Nf3 d6 3. Bc4 Bg4 4. Nc3 g6 5. Nxe5 *';
    MoveLabel? legallAt(int cp) =>
        label(legall, [ev(8, cp: cp, best: 'f3e5'), ev(9, cp: cp)], 8);

    test('a sound queen sacrifice', () {
      expect(legallAt(150), MoveLabel.brilliant);
    });
    test('also when already winning, as on chess.com', () {
      expect(legallAt(900), MoveLabel.brilliant);
    });
    test('not when it leaves the player worse', () {
      expect(legallAt(-100), MoveLabel.best);
    });
    test('only the engine\'s own choice', () {
      expect(
          label(legall,
              [ev(8, cp: 150, best: 'h2h3'), ev(9, cp: 150)], 8),
          MoveLabel.best);
    });
    test('not when another piece than the moved one or the queen hangs', () {
      // 3.h3 leaves the bishop on a6 where Black can take it.
      expect(
          label('1. e4 e5 2. Ba6 Nf6 3. h3 *',
              [ev(4, cp: 150, best: 'h2h3'), ev(5, cp: 150)], 4),
          MoveLabel.best);
    });
    test('says what was sacrificed', () {
      final g = GamePositions.fromPgn(legall);
      final c = MoveClassifier(
          g, {8: ev(8, cp: 150, best: 'f3e5'), 9: ev(9, cp: 150)},
          bookPlies: 0);
      final l = c.classify(8)!;
      expect(c.reason(8, l),
          'A sacrifice: the queen on d1 and the knight on e5 can be taken, '
          'but taking them is bad for Black.');
    });
    test('a piece the check stops the opponent taking is not offered', () {
      // 4.f3 attacks the knight on e4, but after 4...Qh4+ fxe4 is illegal:
      // chess.com calls the check great, not brilliant (game01, move 7).
      expect(
          label('1. e4 e5 2. d4 Nf6 3. dxe5 Nxe4 4. f3 Qh4+ *',
              [ev(7, cp: -150, best: 'd8h4'), ev(8, cp: -150)], 7),
          MoveLabel.best);
    });
    test('an even trade is no sacrifice', () {
      expect(
          label('1. e4 e5 2. Nf3 Nc6 3. Bb5 Nf6 4. Bxc6 *',
              [ev(6, cp: 30, best: 'b5c6'), ev(7, cp: 30)], 6),
          MoveLabel.best);
    });
  });

  group('coach explanations', () {
    test('a hanging piece', () {
      final c = MoveClassifier(
          GamePositions.fromPgn('1. e4 e5 2. Ba6 *'),
          {
            2: ev(2, cp: 30, best: 'g1f3'),
            3: ev(3, cp: -500, best: 'b7a6', pv: 'b7a6 g1f3'),
          },
          bookPlies: 0);
      final l = c.classify(2)!;
      expect(l, MoveLabel.blunder);
      expect(c.reason(2, l),
          'This leaves your bishop on a6 to be taken: bxa6 wins it.');
    });
    test('a quiet move gets no explanation', () {
      final c = MoveClassifier(
          GamePositions.fromPgn('1. e4 *'),
          {0: ev(0, cp: 30, best: 'e2e4'), 1: ev(1, cp: 30)},
          bookPlies: 0);
      expect(c.reason(0, c.classify(0)!), isNull);
    });
  });

  group('miss', () {
    // 2.Ba6?? hangs the bishop; 2...Nf6 doesn't take it.
    const pgn = '1. e4 e5 2. Ba6 Nf6 *';
    List<PositionEval> evals(int cpAfterReply) => [
          ev(2, cp: 30, best: 'g1f3'),
          ev(3, cp: -300, best: 'b7a6', pv: 'b7a6'),
          ev(4, cp: cpAfterReply, pv: 'a6b7 c8b7'),
        ];

    test('not punishing the blunder', () {
      expect(label(pgn, evals(30), 3), MoveLabel.miss);
    });
    test('ending up worse than before the blunder is not just a miss', () {
      expect(label(pgn, evals(300), 3), isNot(MoveLabel.miss));
    });
  });

  test('book moves come first and stop at the first move out of the book', () {
    final book = OpeningBook.parse(
        File('assets/openings/openings.tsv').readAsStringSync());
    const pgn = '1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. Kf1 Nf6 *';
    final evals = [for (var p = 0; p <= 8; p++) ev(p, cp: 30, best: 'a2a3')];
    expect(label(pgn, evals, 5, book: book), MoveLabel.book);
    expect(label(pgn, evals, 6, book: book), isNot(MoveLabel.book));
  });

  group('review', () {
    const pgn = '1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# 1-0';
    final evals = [
      ev(0, cp: 30, best: 'e2e4'),
      ev(1, cp: 30, best: 'e7e5'),
      ev(2, cp: 30, best: 'd1h5'),
      ev(3, cp: 20, best: 'b8c6'),
      ev(4, cp: 20, best: 'f1c4'),
      ev(5, cp: 20, best: 'd8e7'),
      ev(6, mate: 1, best: 'h5f7', pv: 'h5f7'),
      ev(7, terminal: 'checkmate'),
    ];

    test('labels, counts and accuracy', () {
      final r = reviewGame(GamePositions.fromPgn(pgn), evals, OpeningBook.empty);
      expect(r.moves, hasLength(7));
      expect(r.moves.every((m) => m != null), isTrue);
      expect(r.moves[5]!.label, MoveLabel.blunder); // 3...Nf6?? allows mate
      expect(r.moves[5]!.white, isFalse);
      expect(r.moves[6]!.label, MoveLabel.best);
      expect(r.black.count(MoveLabel.blunder), 1);
      expect(r.white.count(MoveLabel.blunder), 0);
      expect(r.white.accuracy, greaterThan(r.black.accuracy!));
      expect(r.opening, isNull);
    });

    test('a partial analysis reviews what is evaluated', () {
      final r = reviewGame(
          GamePositions.fromPgn(pgn), evals.take(4), OpeningBook.empty);
      expect([for (final m in r.moves) m != null],
          [true, true, true, false, false, false, false]);
      expect(r.white.accuracy, isNotNull);
    });
  });
}
