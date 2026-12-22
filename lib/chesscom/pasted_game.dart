/// Turns a pasted PGN into a game like the ones chess.com's API returns, for
/// games chess.com hasn't published yet (or that were played elsewhere).
library;

import 'package:dartchess/dartchess.dart';

import '../analysis/game_positions.dart';
import 'models.dart';

/// Reads [text] as one finished game of standard chess.
///
/// Throws a [FormatException] whose message can be shown to the user. An
/// unfinished game is refused: the app must not help during a game.
ChessComGame gameFromPgn(String text, {DateTime? now}) {
  final pgn = _tidy(text);
  if (pgn.isEmpty) throw const FormatException('Paste a PGN first.');
  final game = PgnGame.parsePgn(pgn);
  final tags = game.headers;
  if (game.moves.mainline().isEmpty) {
    throw FormatException(
      RegExp(r'^\S*chess\.com/\S+$').hasMatch(pgn)
          ? "That's a link to the game, not its PGN. Copy the PGN instead."
          : 'No moves found. Copy the whole PGN and try again.',
    );
  }
  final variant = (tags['Variant'] ?? '').toLowerCase();
  if (!const {'', '?', 'standard', 'chess', 'from position'}.contains(variant)) {
    throw const FormatException('Only standard chess can be analysed.');
  }
  final GamePositions positions;
  try {
    positions = GamePositions.fromPgn(pgn);
  } on FormatException {
    throw const FormatException(
      "One of the moves can't be read. Copy the whole PGN and try again.",
    );
  }

  final end = positions.finalPosition;
  final result = end.isCheckmate
      ? (end.turn == Side.black ? '1-0' : '0-1')
      : end.isStalemate
      ? '1/2-1/2'
      : const {null, '*', '?'}.contains(tags['Result'])
      ? RegExp(r'(?:^|\s)(1-0|0-1|1/2-1/2)$').firstMatch(pgn)?.group(1)
      : tags['Result'];
  if (!const {'1-0', '0-1', '1/2-1/2'}.contains(result)) {
    throw const FormatException(
      'This PGN has no result. Only finished games can be analysed.',
    );
  }
  final ending = end.isCheckmate
      ? 'checkmated'
      : end.isStalemate
      ? 'stalemate'
      : _ending(tags['Termination'] ?? '', drawn: result == '1/2-1/2');

  String? tag(String name) {
    final value = tags[name]?.trim();
    return value == null || value.isEmpty || value == '?' || value == '-'
        ? null
        : value;
  }

  Map<String, Object> player(String side, String win) => {
    'username': tag(side) ?? side,
    'rating': int.tryParse(tag('${side}Elo') ?? '') ?? 0,
    'result': result == win ? 'win' : ending,
  };

  final timeControl = tag('TimeControl') ?? '';
  final white = player('White', '1-0');
  final black = player('Black', '0-1');
  return ChessComGame.fromJson({
    'url': 'pasted/${pastedId('${white['username']}', '${black['username']}', positions)}',
    'pgn': pgn,
    'fen': positions.fens.last,
    'rules': 'chess',
    'time_class': _timeClass(timeControl),
    'time_control': timeControl,
    'end_time':
        (_time(tags) ?? now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000,
    'white': white,
    'black': black,
    'eco': ?tag('ECOUrl'),
    'pasted': true,
    // Elsewhere the names aren't chess.com accounts: no pictures for them.
    if (!'${tags['Site']} ${tags['Link']}'.toLowerCase().contains('chess.com'))
      'other_site': true,
  });
}

/// Messengers and share sheets sometimes put everything on one line; the
/// parser wants each tag on its own.
String _tidy(String text) => text
    .replaceAll('\uFEFF', '')
    .replaceAll('\u00A0', ' ')
    .replaceAll('\r\n', '\n')
    .replaceAll(RegExp(r'"\][ \t]+(?=\S)'), '"]\n')
    .trim();

/// chess.com's result code for the player who didn't win, from its
/// Termination tag ("Hikaru won by resignation"); a plain one if unclear.
String _ending(String termination, {required bool drawn}) {
  final t = termination.toLowerCase();
  if (drawn) {
    if (t.contains('repetition')) return 'repetition';
    if (t.contains('timeout')) return 'timevsinsufficient';
    if (t.contains('insufficient')) return 'insufficient';
    if (t.contains('50')) return '50move';
    if (t.contains('agreement')) return 'agreed';
    return 'draw';
  }
  if (t.contains('resignation')) return 'resigned';
  if (t.contains('on time')) return 'timeout';
  if (t.contains('abandoned')) return 'abandoned';
  return 'lose';
}

/// chess.com's classes: the time for a 40-move game decides.
String _timeClass(String control) {
  if (control.contains('/')) return 'daily';
  final parts = control.split('+');
  final base = int.tryParse(parts.first);
  if (base == null) return '';
  final total =
      base + 40 * (parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0);
  return total < 180
      ? 'bullet'
      : total < 600
      ? 'blitz'
      : 'rapid';
}

/// When the game ended (or began, or just its day); null if not given.
DateTime? _time(PgnHeaders tags) {
  for (final (day, time) in const [
    ('EndDate', 'EndTime'),
    ('UTCDate', 'UTCTime'),
    ('Date', 'EndTime'),
  ]) {
    final d = RegExp(r'^(\d{4})\.(\d\d)\.(\d\d)$').firstMatch(tags[day] ?? '');
    if (d == null) continue;
    final t = RegExp(r'^(\d+):(\d+):(\d+)').firstMatch(tags[time] ?? '');
    int n(RegExpMatch? m, int i) => m == null ? 0 : int.parse(m[i]!);
    // No time: midday, so the day is right in most time zones.
    return DateTime.utc(
      n(d, 1), n(d, 2), n(d, 3), //
      t == null ? 12 : n(t, 1), n(t, 2), n(t, 3),
    );
  }
  return null;
}

/// The id a pasted game is stored under: from its players and moves, because
/// the link in a PGN isn't the one chess.com's API lists the game with. The
/// published game gives the same id, which is how its analysis is found.
String pastedId(String white, String black, GamePositions positions) =>
    'pgn-${_hash([
      white.toLowerCase(),
      black.toLowerCase(),
      positions.fens.first,
      ...positions.moves,
    ].join('|'))}';

/// FNV-1a.
String _hash(String s) {
  var h = 0xcbf29ce484222325;
  for (final c in s.codeUnits) {
    h = (h ^ c) * 0x100000001b3;
  }
  return h.toUnsigned(63).toRadixString(16);
}
