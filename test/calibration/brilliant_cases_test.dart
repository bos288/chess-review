/// Moves from the reference set that show what the brilliant rule is for.
library;

import 'dart:io';

import 'package:chess_review/analysis/classifier.dart';
import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/game_review.dart';
import 'package:chess_review/analysis/openings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'reference.dart';

MoveReview _move(String game, int ply, String san) {
  final ref = ReferenceGame.load(File('test/reference/$game.json'));
  final g = GamePositions.fromPgn(ref.pgn);
  expect(g.sans[ply], san);
  return reviewGame(
    g,
    ref.loadEvals()!,
    OpeningBook.empty,
    whiteRating: ref.ratings.$1,
    blackRating: ref.ratings.$2,
  ).moves[ply]!;
}

void main() {
  test('the moved piece is offered, in a position already won', () {
    final queen = _move('game07', 85, 'Qxg2+');
    expect(queen.label, MoveLabel.brilliant);
    expect(queen.reason, contains('the queen on g2'));
    expect(_move('game109', 65, 'Rxe3').label, MoveLabel.brilliant);
  });

  test('a king move that leaves a bishop hanging is only best', () {
    final kh2 = _move('game101', 95, 'Kh2');
    expect(kh2.label, MoveLabel.best);
  });
}
