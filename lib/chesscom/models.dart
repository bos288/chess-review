/// chess.com Published-Data API types (https://www.chess.com/news/view/published-data-api).
library;

enum TimeClass { bullet, blitz, rapid, daily, other }

TimeClass _timeClass(String? s) => switch (s) {
  'bullet' => TimeClass.bullet,
  'blitz' => TimeClass.blitz,
  'rapid' => TimeClass.rapid,
  'daily' => TimeClass.daily,
  _ => TimeClass.other,
};

/// How the game ended for one player, simplified.
enum Outcome { win, loss, draw }

const _drawResults = {
  'draw', // a pasted PGN that doesn't say how
  'agreed',
  'repetition',
  'stalemate',
  'insufficient',
  '50move',
  'timevsinsufficient',
};

Outcome _outcome(String result) => result == 'win'
    ? Outcome.win
    : _drawResults.contains(result)
    ? Outcome.draw
    : Outcome.loss;

class Player {
  const Player({
    required this.username,
    required this.rating,
    required this.result,
  });

  factory Player.fromJson(Map<String, dynamic> j) => Player(
    username: j['username'] as String,
    rating: (j['rating'] as num?)?.toInt() ?? 0,
    result: j['result'] as String? ?? '',
  );

  final String username;
  final int rating;

  /// chess.com's raw result code: win, checkmated, resigned, timeout, agreed…
  final String result;

  Outcome get outcome => _outcome(result);
}

class ChessComGame {
  const ChessComGame({
    required this.url,
    required this.pgn,
    required this.rules,
    required this.timeClass,
    required this.timeControl,
    required this.endTime,
    required this.rated,
    required this.white,
    required this.black,
    this.ecoUrl,
    this.accuracyWhite,
    this.accuracyBlack,
    this.raw = const {},
  });

  factory ChessComGame.fromJson(Map<String, dynamic> j) {
    final acc = j['accuracies'] as Map<String, dynamic>?;
    return ChessComGame(
      url: j['url'] as String,
      pgn: j['pgn'] as String? ?? '',
      rules: j['rules'] as String? ?? '',
      timeClass: _timeClass(j['time_class'] as String?),
      timeControl: j['time_control'] as String? ?? '',
      endTime: DateTime.fromMillisecondsSinceEpoch(
        ((j['end_time'] as num?)?.toInt() ?? 0) * 1000,
        isUtc: true,
      ),
      rated: j['rated'] as bool? ?? false,
      white: Player.fromJson(j['white'] as Map<String, dynamic>),
      black: Player.fromJson(j['black'] as Map<String, dynamic>),
      ecoUrl: j['eco'] as String?,
      accuracyWhite: (acc?['white'] as num?)?.toDouble(),
      accuracyBlack: (acc?['black'] as num?)?.toDouble(),
      raw: j,
    );
  }

  /// The API's JSON for this game, kept so an analysis can store the game's
  /// own record (fromJson(raw) rebuilds it).
  final Map<String, dynamic> raw;

  /// e.g. https://www.chess.com/game/live/123456789
  final String url;
  final String pgn;

  /// `chess` for standard chess; `chess960`, `crazyhouse`, … otherwise.
  final String rules;
  final TimeClass timeClass;
  final String timeControl;
  final DateTime endTime;
  final bool rated;
  final Player white;
  final Player black;

  /// chess.com's opening page, e.g. .../openings/Sicilian-Defense-Najdorf...
  final String? ecoUrl;

  /// chess.com's own accuracies; present only if the game was reviewed on
  /// chess.com. Useful as calibration data.
  final double? accuracyWhite;
  final double? accuracyBlack;

  /// The number at the end of [url].
  String get number => url.substring(url.lastIndexOf('/') + 1);

  /// The key analyses are stored under. chess.com numbers live and daily
  /// games separately, so daily games get a prefix; live games keep the
  /// bare number, which analyses saved before the prefix existed use.
  String get id => url.contains('/daily/') ? 'daily-$number' : number;

  /// False if the players' names aren't chess.com accounts (a pasted game
  /// from elsewhere), so nobody else's picture is shown for them.
  bool get chessComPlayers => raw['other_site'] != true;

  bool get isStandardChess => rules == 'chess' && pgn.isNotEmpty;

  /// True if [username] played White (case-insensitive).
  bool playedWhite(String username) =>
      white.username.toLowerCase() == username.toLowerCase();

  /// The final position, from the API's `fen` or the PGN's CurrentPosition
  /// tag; null if neither is there.
  String? get finalFen =>
      raw['fen'] as String? ??
      RegExp(r'\[CurrentPosition "([^"]+)"\]').firstMatch(pgn)?.group(1);

  /// Opening name from chess.com's eco URL, for the list before we have our
  /// own book data, e.g. "Sicilian Defense Najdorf Variation".
  String? get openingName {
    final u = ecoUrl;
    if (u == null) return null;
    final slug = u.substring(u.lastIndexOf('/') + 1);
    // Drop the trailing move list chess.com appends ("...-3.Nf3-Nc6").
    final name = slug.split(RegExp(r'-\d+\.')).first.replaceAll('-', ' ');
    return name.isEmpty ? null : name;
  }
}

/// One month of games, e.g. 2026/12.
class ArchiveMonth implements Comparable<ArchiveMonth> {
  const ArchiveMonth(this.year, this.month);

  /// Parses `https://api.chess.com/pub/player/x/games/2026/12`.
  factory ArchiveMonth.fromUrl(String url) {
    final parts = url.split('/');
    return ArchiveMonth(
      int.parse(parts[parts.length - 2]),
      int.parse(parts[parts.length - 1]),
    );
  }

  final int year;
  final int month;

  String get path => '$year/${month.toString().padLeft(2, '0')}';

  /// Past months never change; the current month still gains games.
  bool isComplete(DateTime nowUtc) =>
      year < nowUtc.year || (year == nowUtc.year && month < nowUtc.month);

  ArchiveMonth get previous =>
      month == 1 ? ArchiveMonth(year - 1, 12) : ArchiveMonth(year, month - 1);

  @override
  int compareTo(ArchiveMonth o) =>
      year != o.year ? year.compareTo(o.year) : month.compareTo(o.month);

  @override
  bool operator ==(Object other) =>
      other is ArchiveMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => path;
}

/// What we show of a chess.com player besides the name: their picture and
/// title (GM, IM, ...), from `/pub/player/{username}`.
class PlayerProfile {
  const PlayerProfile({
    required this.username,
    this.avatarUrl,
    this.title,
    this.country,
  });

  factory PlayerProfile.fromJson(String username, Map<String, dynamic> j) {
    final avatar = j['avatar'] as String?;
    return PlayerProfile(
      username: username,
      // Only chess.com's own image host, over HTTPS.
      avatarUrl: avatar != null && avatar.startsWith('https://')
          ? avatar
          : null,
      title: j['title'] as String?,
      country: _countryCode(j['country'] as String?),
    );
  }

  /// "https://api.chess.com/pub/country/US" -> "US".
  static String? _countryCode(String? url) {
    if (url == null) return null;
    final code = url.substring(url.lastIndexOf('/') + 1).toUpperCase();
    return RegExp(r'^[A-Z]{2}$').hasMatch(code) ? code : null;
  }

  /// Lowercase.
  final String username;
  final String? avatarUrl;
  final String? title;

  /// chess.com's two-letter country code: ISO 3166 ("US"), or one of its
  /// own X- codes ("XE" England, "XX" international).
  final String? country;
}
