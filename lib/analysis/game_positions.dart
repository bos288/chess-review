/// Turns a game's PGN into the list of positions the engine evaluates.
library;

import 'package:dartchess/dartchess.dart';

/// Every position of a game, from the start to after the last move.
///
/// `fens[i]` is the position before move `i` (0-based ply), so
/// `fens.length == moves.length + 1`, and `moves[i]` (UCI) is the move played
/// from `fens[i]`.
class GamePositions {
  const GamePositions({
    required this.fens,
    required this.moves,
    required this.sans,
    required this.finalPosition,
  });

  /// Parses the mainline of [pgn]. Throws [FormatException] if a move is
  /// illegal or the PGN isn't standard chess.
  factory GamePositions.fromPgn(String pgn) {
    final game = PgnGame.parsePgn(pgn);
    Position pos;
    try {
      pos = PgnGame.startingPosition(game.headers);
    } on PositionSetupException catch (e) {
      throw FormatException('Unsupported game setup: $e');
    }
    if (pos is! Chess) throw const FormatException('Not standard chess');

    final fens = [pos.fen];
    final moves = <String>[];
    final sans = <String>[];
    var ply = 0;
    for (final node in game.moves.mainline()) {
      final move = pos.parseSan(node.san);
      if (move == null) {
        throw FormatException('Illegal move ${node.san} at ply $ply');
      }
      moves.add(engineUci(pos, move));
      sans.add(node.san);
      pos = pos.play(move);
      fens.add(pos.fen);
      ply++;
    }
    return GamePositions(
      fens: fens,
      moves: moves,
      sans: sans,
      finalPosition: pos,
    );
  }

  final List<String> fens;
  final List<String> moves;
  final List<String> sans;
  final Position finalPosition;

  int get plyCount => moves.length;

  /// [move] in UCI as engines write it. dartchess encodes castling as the
  /// king capturing its own rook (`e1h1`); Stockfish, like standard UCI,
  /// writes the king's two-square move (`e1g1`). dartchess accepts both
  /// forms when playing a move.
  static String engineUci(Position pos, Move move) {
    if (move is NormalMove &&
        pos.board.kings.has(move.from) &&
        pos.board.bySide(pos.turn).has(move.to)) {
      final file = move.to > move.from ? File.g : File.c;
      return move.from.name + Square.fromCoords(file, move.from.rank).name;
    }
    return move.uci;
  }

  /// True if White is to move in `fens[ply]`.
  static bool whiteToMove(String fen) => fen.split(' ')[1] == 'w';
}
