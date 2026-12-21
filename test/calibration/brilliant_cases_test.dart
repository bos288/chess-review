/// Brilliant moves from the reference set that the rule must keep finding.
library;

import 'dart:io';

import 'package:chess_review/analysis/classifier.dart';
import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/game_review.dart';
import 'package:chess_review/analysis/openings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'reference.dart';

void main() {
  test('17. Nc4 in game01: the bishop left on b5 is a sacrifice, though it '
      'was attacked a move earlier (Black was in check then)', () {
    final ref = ReferenceGame.load(File('test/reference/game01.json'));
    final g = GamePositions.fromPgn(ref.pgn);
    final review = reviewGame(
      g,
      ref.loadEvals()!,
      OpeningBook.empty,
      whiteRating: ref.ratings.$1,
      blackRating: ref.ratings.$2,
    );
    final ply = g.sans.indexOf('Nc4');
    expect(review.moves[ply]!.label, MoveLabel.brilliant);
    expect(review.moves[ply]!.reason, contains('the bishop on b5'));
  });
}
