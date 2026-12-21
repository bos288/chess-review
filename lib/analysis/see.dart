/// Static exchange evaluation (SEE) and material counting.
///
/// SEE answers: if [side] starts capturing on a square, always recapturing
/// with its least valuable piece and stopping when that stops paying, how
/// much material does it win? It looks at one square only (no pins, no
/// checks elsewhere), which is the usual, deliberately cheap approximation.
library;

import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';

/// Material values in pawns. The king is "priceless" so that capturing into
/// a defended square with the king is never a winning exchange.
int pieceValue(Role role) => switch (role) {
      Role.pawn => 1,
      Role.knight => 3,
      Role.bishop => 3,
      Role.rook => 5,
      Role.queen => 9,
      Role.king => 1000,
    };

const _rolesByValue = [
  Role.pawn,
  Role.knight,
  Role.bishop,
  Role.rook,
  Role.queen,
  Role.king,
];

/// Material [side] wins (in pawns, ≥ 0 unless forced) by starting an
/// exchange on [square] against the piece standing there. 0 if [side] has no
/// attacker or the square is empty. Negative values mean starting the
/// exchange loses material (the caller can simply not start it).
int see(Board board, Square square, Side side) {
  final target = board.pieceAt(square);
  if (target == null) return 0;

  var occupied = board.occupied;
  final gains = <int>[];
  var victimValue = pieceValue(target.role);
  var mover = side;

  while (true) {
    final attackers =
        board.attacksTo(square, mover, occupied: occupied).intersect(occupied);
    Square? from;
    Role? role;
    for (final r in _rolesByValue) {
      final s = attackers.intersect(board.byRole(r)).first;
      if (s != null) {
        from = s;
        role = r;
        break;
      }
    }
    if (from == null) break;
    // This capture wins the current victim; what it then risks is itself.
    gains.add(victimValue);
    victimValue = pieceValue(role!);
    // Removing the capturer from the board reveals x-ray attackers behind it.
    occupied = occupied.withoutSquare(from);
    mover = mover.opposite;
  }

  if (gains.isEmpty) return 0;
  // Fold from the end: each side only continues the exchange if it helps.
  var result = 0;
  for (var i = gains.length - 1; i >= 0; i--) {
    result = gains[i] - result;
    if (i > 0 && result < 0) result = 0; // that capture is simply not made
  }
  return result;
}

/// [side]'s material minus the opponent's, in pawns (kings excluded).
int materialBalance(Board board, Side side) {
  var total = 0;
  for (final r in _rolesByValue.take(5)) {
    total += pieceValue(r) *
        (board.piecesOf(side, r).squares.length -
            board.piecesOf(side.opposite, r).squares.length);
  }
  return total;
}

/// The pieces of [side] that are gone from [board], by role (pawn,
/// knight, bishop, rook, queen), counted from the starting set. A promoted
/// piece beyond the starting count stands for a pawn that wasn't captured.
Map<Role, int> missingPieces(Board board, Side side) {
  const start = {
    Role.pawn: 8,
    Role.knight: 2,
    Role.bishop: 2,
    Role.rook: 2,
    Role.queen: 1,
  };
  var promoted = 0;
  final missing = <Role, int>{};
  for (final MapEntry(key: role, value: n) in start.entries) {
    final have = board.piecesOf(side, role).size;
    if (role != Role.pawn && have > n) promoted += have - n;
    missing[role] = math.max(0, n - have);
  }
  missing[Role.pawn] = math.max(
    0,
    start[Role.pawn]! - board.piecesOf(side, Role.pawn).size - promoted,
  );
  return missing;
}

/// Squares of [side]'s knights, bishops, rooks and queens that the opponent
/// can capture winning more than [margin] pawns by exchange.
List<Square> unsafePieces(Board board, Side side, {int margin = 0}) => [
      for (final sq in board.bySide(side).squares)
        if (board.roleAt(sq) case final role?
            when role != Role.pawn && role != Role.king)
          if (see(board, sq, side.opposite) > margin) sq,
    ];
