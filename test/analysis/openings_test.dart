import 'dart:io';

import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/openings.dart';
import 'package:flutter_test/flutter_test.dart';

/// EPD after each move of [pgn].
List<String> epds(String pgn) =>
    [for (final f in GamePositions.fromPgn(pgn).fens.skip(1)) OpeningBook.epd(f)];

void main() {
  test('the bundled book', () {
    final book = OpeningBook.parse(
        File('assets/openings/openings.tsv').readAsStringSync());
    expect(book.length, greaterThan(5000));

    final g = GamePositions.fromPgn(
        '1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. Kf1 Nf6 *');
    expect(book.bookPlies(g.fens), 6);
    final opening = book.openingOf(g.fens)!;
    expect(opening.eco, 'C50');
    expect(opening.name, 'Italian Game: Giuoco Piano');
  });

  test('positions are found whatever the move order', () {
    final named = epds('1. e4 e5 2. Nf3 Nc6').last;
    final tsv = [
      ...epds('1. e4 e5 2. Nf3 Nc6').take(3),
      ...epds('1. Nf3 Nc6 2. e4 e5').take(3),
      '$named\tC44\tKing\'s Knight Opening: Normal Variation',
    ].join('\n');
    final book = OpeningBook.parse(tsv);

    final g = GamePositions.fromPgn('1. Nf3 Nc6 2. e4 e5 3. Bb5 *');
    expect(book.bookPlies(g.fens), 4);
    expect(book.openingOf(g.fens)?.eco, 'C44');
  });

  test('book moves stop at the first move out of the book, '
      'but the name is found past it', () {
    final e = epds('1. e4 e5 2. Nf3 Nc6');
    // The position after 2.Nf3 is missing, so 2...Nc6 isn't a book move,
    // though the game still reaches the named position.
    final book = OpeningBook.parse([e[0], e[1], '${e[3]}\tC44\tX'].join('\n'));
    final g = GamePositions.fromPgn('1. e4 e5 2. Nf3 Nc6 *');
    expect(book.bookPlies(g.fens), 2);
    expect(book.openingOf(g.fens)?.name, 'X');
    expect(book.openingOf(g.fens, maxPlies: 3), isNull);
  });

  test('empty book', () {
    final g = GamePositions.fromPgn('1. e4 e5 *');
    expect(OpeningBook.empty.bookPlies(g.fens), 0);
    expect(OpeningBook.empty.openingOf(g.fens), isNull);
  });
}
