/// Parsing of chess.com game links that users paste.
library;

/// A game identified by a pasted link.
class GameLink {
  const GameLink({required this.kind, required this.id});

  /// `live` or `daily`.
  final String kind;
  final String id;

  /// The canonical URL, as it appears in the API's `url` field.
  String get url => 'https://www.chess.com/game/$kind/$id';

  @override
  bool operator ==(Object other) =>
      other is GameLink && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);
}

// Accepts the shapes chess.com uses:
//   https://www.chess.com/game/live/123456789
//   chess.com/game/daily/123?move=12
//   https://www.chess.com/live/game/123456789   (older)
//   https://www.chess.com/daily/game/123456789  (older)
//   https://www.chess.com/analysis/game/live/123456789
final _patterns = [
  RegExp(r'chess\.com/(?:analysis/)?game/(live|daily)/(\d+)'),
  RegExp(r'chess\.com/(live|daily)/game/(\d+)'),
];

/// Returns the game a pasted text links to, or null if it isn't a chess.com
/// game link.
GameLink? parseGameLink(String text) {
  for (final p in _patterns) {
    final m = p.firstMatch(text.trim());
    if (m != null) return GameLink(kind: m.group(1)!, id: m.group(2)!);
  }
  return null;
}
