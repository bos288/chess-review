/// Book moves and opening names from lichess-org/chess-openings (CC0), with
/// more book positions from Scid (GPL) and the Lichess game database (CC0),
/// converted by `tool/build_openings.dart` into assets/openings/openings.tsv.
library;

import 'dart:math' as math;

/// An opening's ECO code and name, e.g. `C50`, `Italian Game`.
class Opening {
  const Opening(this.eco, this.name);

  final String eco;
  final String name;

  @override
  String toString() => '$eco $name';
}

/// The set of book positions, keyed by EPD (the first four FEN fields), so
/// transpositions are found whatever the move order.
class OpeningBook {
  OpeningBook._(this._positions);

  /// Parses the generated TSV: `epd` or `epd<TAB>eco<TAB>name` per line.
  factory OpeningBook.parse(String tsv) {
    final positions = <String, Opening?>{};
    for (final line in tsv.split('\n')) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final cols = line.trimRight().split('\t');
      positions[cols[0]] = cols.length >= 3 ? Opening(cols[1], cols[2]) : null;
    }
    return OpeningBook._(positions);
  }

  static final empty = OpeningBook._(const {});

  final Map<String, Opening?> _positions;

  int get length => _positions.length;

  bool contains(String fen) => _positions.containsKey(epd(fen));

  /// The opening named after exactly this position, if any.
  Opening? named(String fen) => _positions[epd(fen)];

  /// How many plies from the start are book: move `i` is book when the
  /// position after it (`fens[i + 1]`) is in the book and every earlier move
  /// was book too. [fens] starts with the position before the first move.
  int bookPlies(List<String> fens) {
    var n = 0;
    while (n + 1 < fens.length && contains(fens[n + 1])) {
      n++;
    }
    return n;
  }

  /// The most specific named opening the game reached in its first
  /// [maxPlies] plies. Like Lichess, this looks past the end of the book
  /// moves, so a game that transposes into a named line later still gets
  /// its name.
  Opening? openingOf(List<String> fens, {int maxPlies = 40}) {
    for (var i = math.min(maxPlies, fens.length - 1); i >= 1; i--) {
      final opening = named(fens[i]);
      if (opening != null) return opening;
    }
    return null;
  }

  static String epd(String fen) => fen.split(' ').take(4).join(' ');
}
