/// Small display helpers (no intl dependency needed yet).
library;

import '../chesscom/models.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "12 Dec 2026", in local time.
String formatDate(DateTime t) {
  final l = t.toLocal();
  return '${l.day} ${_months[l.month - 1]} ${l.year}';
}

/// "Today", "Yesterday" or "12 Dec 2026", in local time.
String formatDay(DateTime t, {DateTime? now}) {
  DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  final ago = day(
    (now ?? DateTime.now()).toLocal(),
  ).difference(day(t.toLocal())).inDays;
  return switch (ago) {
    0 => 'Today',
    1 => 'Yesterday',
    _ => formatDate(t),
  };
}

/// One player's score as in a tournament table: 1, 0 or ½.
String formatScore(Outcome o) => switch (o) {
  Outcome.win => '1',
  Outcome.loss => '0',
  Outcome.draw => '½',
};

/// Points from several games: "0", "½", "2", "2½".
String formatPoints(Iterable<Outcome> results) {
  var halves = 0;
  for (final o in results) {
    halves += switch (o) {
      Outcome.win => 2,
      Outcome.draw => 1,
      Outcome.loss => 0,
    };
  }
  final whole = halves ~/ 2;
  if (halves.isEven) return '$whole';
  return whole == 0 ? '½' : '$whole½';
}

/// How the game ended, from chess.com's result codes; null if unknown.
String? endReason(ChessComGame g) {
  final code = g.white.result == 'win' ? g.black.result : g.white.result;
  return switch (code) {
    'checkmated' => 'Checkmate',
    'resigned' => 'Resignation',
    'timeout' => 'Time',
    'abandoned' => 'Abandoned',
    'agreed' => 'Agreement',
    'repetition' => 'Repetition',
    'stalemate' => 'Stalemate',
    'insufficient' => 'Insufficient material',
    '50move' => '50-move rule',
    'timevsinsufficient' => 'Time',
    _ => null,
  };
}

/// chess.com time controls: "180" → "3 min", "180+2" → "3+2",
/// "1/86400" → "1 day", "600+5" → "10+5", "30" → "30 s".
String formatTimeControl(String tc) {
  if (tc.contains('/')) {
    final seconds = int.tryParse(tc.split('/').last) ?? 0;
    final days = seconds ~/ 86400;
    return days == 1 ? '1 day' : '$days days';
  }
  final parts = tc.split('+');
  final base = int.tryParse(parts.first);
  if (base == null) return tc;
  final baseText = base % 60 == 0 ? '${base ~/ 60}' : '$base s';
  if (parts.length > 1) return '$baseText+${parts[1]}';
  return base % 60 == 0 ? '$baseText min' : baseText;
}

String timeClassName(TimeClass c) => switch (c) {
      TimeClass.bullet => 'Bullet',
      TimeClass.blitz => 'Blitz',
      TimeClass.rapid => 'Rapid',
      TimeClass.daily => 'Daily',
      TimeClass.other => 'Other',
    };

/// A stored evaluation for display, from White's point of view:
/// "+1.25", "-0.40", "M3", "-M2", or the result for finished positions.
String formatEval({String? terminal, int? cp, int? mate, required bool whiteToMove}) {
  if (terminal == 'checkmate') return whiteToMove ? '0-1' : '1-0';
  if (terminal == 'stalemate') return '½-½';
  if (mate != null) return mate > 0 ? 'M$mate' : '-M${-mate}';
  final pawns = (cp ?? 0) / 100;
  return '${pawns >= 0 ? '+' : ''}${pawns.toStringAsFixed(2)}';
}

/// "2 min 5 s", "40 s".
String formatDuration(Duration d) {
  final s = d.inSeconds;
  return s >= 60 ? '${s ~/ 60} min ${s % 60} s' : '$s s';
}

/// The time one search takes, like `0.4 s`, `12 s` or `2 min`.
String formatSearchTime(double seconds) {
  if (seconds < 0.1) return 'under 0.1 s';
  if (seconds < 9.95) return '${seconds.toStringAsFixed(1)} s';
  if (seconds < 59.5) return '${seconds.round()} s';
  return '${(seconds / 60).round()} min';
}
