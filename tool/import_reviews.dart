/// Turns chess.com Game Reviews the user saved into calibration reference
/// games (CLAUDE.md, "Calibration and testing").
///
///     dart run tool/import_reviews.dart
///
/// Reads the files made by the "Save review" button (chess-review-*.json in
/// the Downloads folder or calibrgames/) and whole pages saved by hand (.html
/// in calibrgames/, which git ignores). For each game not imported before, it
/// takes chess.com's label for every move from the file, then fetches the game itself (moves, ratings,
/// chess.com's accuracies) from the public monthly archive: one request per
/// game. It writes test/reference/gameNN.json with no usernames, and
/// remembers imported game ids in calibrgames/imported.json.
library;

import 'dart:convert';
import 'dart:io';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:http/http.dart' as http;

const _pages = 'calibrgames';
const _index = '$_pages/imported.json';
const _out = 'test/reference';
const _userAgent =
    'ChessReview/0.1 (open-source game review app; calibration import)';

/// chess.com's graph classes to our label names; null = not compared.
const _labels = {
  'brilliant': 'brilliant',
  'greatFind': 'great',
  'bestMove': 'best',
  'excellent': 'excellent',
  'good': 'good',
  'book': 'book',
  'inaccuracy': 'inaccuracy',
  'mistake': 'mistake',
  'miss': 'miss',
  'blunder': 'blunder',
  'forced': 'best', // the only legal move
  'skills': null, // feature markers, not move qualities
  'tricky': null,
};

Future<void> main() async {
  Directory(_pages).createSync();
  final indexFile = File(_index);
  final imported = indexFile.existsSync()
      ? (jsonDecode(indexFile.readAsStringSync()) as Map<String, dynamic>)
            .cast<String, String>()
      : <String, String>{};

  final home =
      Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
  final pages = [
    for (final dir in [
      Directory(_pages),
      if (home != null) Directory('$home/Downloads'),
    ])
      if (dir.existsSync())
        for (final f in dir.listSync().whereType<File>())
          if (_buttonFile.hasMatch(f.uri.pathSegments.last) ||
              (dir.path == _pages && f.path.toLowerCase().endsWith('.html')))
            f,
  ]..sort((a, b) => a.path.compareTo(b.path));
  final scanned = _scannedGames();
  final archives = <Uri, List<Map<String, dynamic>>>{};

  final client = http.Client();
  var added = 0, failed = 0;
  try {
    for (final page in pages) {
      final name = page.uri.pathSegments.last;
      try {
        final text = page.readAsStringSync();
        final p = name.endsWith('.json')
            ? ReviewPage.fromButton(text)
            : ReviewPage.fromHtml(text);
        if (imported.containsKey(p.id)) {
          stdout.writeln('skip  $name (already ${imported[p.id]})');
          continue;
        }
        final game = await _findGame(
          client,
          p,
          archives,
          _scannedMonth(scanned[p.id] as Map<String, dynamic>?),
        );
        final ref = _reference(
          p,
          game,
          suggested: (scanned[p.id]?['picks'] as List?)?.isNotEmpty ?? false,
        );
        final file = _nextFile();
        file.writeAsStringSync(_encode(ref));
        imported[p.id] = file.uri.pathSegments.last.replaceAll('.json', '');
        indexFile.writeAsStringSync(
          const JsonEncoder.withIndent(' ').convert(imported),
        );
        added++;
        stdout.writeln(
          'added ${file.path}  (${ref['timeClass']}, '
          '${ref['whiteRating']} vs ${ref['blackRating']}, '
          '${(ref['moves'] as List).length} plies)',
        );
      } on FormatException catch (e) {
        // One bad file must not hold up the others.
        failed++;
        stderr.writeln('FAIL  $name: ${e.message}');
      }
    }
  } finally {
    client.close();
  }
  stdout.writeln(
    '\n$added added, $failed failed, ${imported.length} in total.',
  );
  if (failed > 0) exitCode = 1;
}

/// The button's downloads, including the browser's "name (1).json" copies.
final _buttonFile = RegExp(
  r'^chess-review-(live|daily)-\d+( ?\(\d+\))?\.json$',
);

/// Games the finder scanned (test/calibration/find_games_test.dart), by id.
Map<String, dynamic> _scannedGames() {
  final f = File('$_pages/scanned.json');
  if (!f.existsSync()) return const {};
  return jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
}

/// The month the finder saw the game in; null if it never did.
(int, int)? _scannedMonth(Map<String, dynamic>? scanned) {
  if (scanned == null) return null;
  final d = DateTime.parse(scanned['date'] as String);
  return (d.year, d.month);
}

/// What one saved review says: which game it is, and chess.com's labels.
class ReviewPage {
  ReviewPage(
    this.white,
    this.black,
    this.kind,
    this.id,
    this.month,
    this.labels, {
    this.fromButton = false,
  });

  /// A file made by tool/review_button/button.js.
  factory ReviewPage.fromButton(String json) {
    final j = jsonDecode(json);
    if (j is! Map<String, dynamic> || j['format'] != 'chess-review-button-1') {
      throw const FormatException('not a file from the Save review button');
    }
    if (j case {
      'kind': final String kind,
      'id': final String id,
      'title': final String title,
      'date': final String? date,
      'labels': final List<dynamic> labels,
    }) {
      final names = RegExp(r'^\s*(.+?)\s+vs\.\s+(.+?)\s*\|').firstMatch(title);
      final d = RegExp(r'^(20\d\d)\.(\d\d)\.\d\d$').firstMatch(date ?? '');
      if (names == null) {
        throw const FormatException('no player names in the file');
      }
      return ReviewPage(
        names.group(1)!,
        names.group(2)!,
        kind,
        id,
        d == null ? null : (int.parse(d.group(1)!), int.parse(d.group(2)!)),
        _ourLabels([for (final l in labels) '$l']),
        fromButton: true,
      );
    }
    throw const FormatException('the file is incomplete');
  }

  /// A whole review page saved by hand.
  factory ReviewPage.fromHtml(String html) {
    final title = RegExp(r'<title>\s*(.+?)\s+vs\.\s+(.+?)\s*\|')
        .firstMatch(html);
    if (title == null) {
      throw const FormatException('not a chess.com analysis page (no title)');
    }
    final link = RegExp(r'chess\.com/(?:analysis/)?game/(live|daily)/(\d+)')
        .firstMatch(html);
    if (link == null) throw const FormatException('no game link in the page');
    final date = RegExp(r'(20\d\d)\.(\d\d)\.\d\d').firstMatch(html);
    if (date == null) throw const FormatException('no game date in the page');

    // One graph point per move, left to right.
    final points = [
      for (final m in RegExp(
        r'<path[^>]*d="M ([-\d.e+]+) [-\d.e+]+ A 4[^"]*"[^>]*'
        r'class="highcharts-point[^"]*analysis-([A-Za-z]+)-bg',
      ).allMatches(html))
        (double.parse(m.group(1)!), m.group(2)!),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    if (points.isEmpty) {
      throw const FormatException(
        'no move labels: save the page after the review has loaded, '
        'as "Webpage, Complete"',
      );
    }
    return ReviewPage(
      title.group(1)!,
      title.group(2)!,
      link.group(1)!,
      link.group(2)!,
      (int.parse(date.group(1)!), int.parse(date.group(2)!)),
      _ourLabels([for (final (_, l) in points) l]),
    );
  }

  static List<String?> _ourLabels(List<String> theirs) => [
    for (final l in theirs)
      if (_labels.containsKey(l))
        _labels[l]
      else
        throw FormatException('unknown chess.com label "$l"'),
  ];

  final String white, black, kind, id;

  /// Year and month the game was probably played; null if unknown.
  final (int, int)? month;
  final bool fromButton;
  final List<String?> labels;
}

/// The game from a player's monthly archive: the month the finder saw it in,
/// if it did, then the file's month, then
/// the month after (a game that ended after midnight on the last day), then
/// back through the last year (the button's date is only a hint).
Future<Map<String, dynamic>> _findGame(
  http.Client client,
  ReviewPage p,
  Map<Uri, List<Map<String, dynamic>>> archives,
  (int, int)? scannedMonth,
) async {
  final now = DateTime.now().toUtc();
  final months = {
    ?scannedMonth,
    if (p.month case (final y, final m)?) ...[
      (y, m),
      m == 12 ? (y + 1, 1) : (y, m + 1),
    ],
    if (p.fromButton)
      for (var back = 0; back < 12; back++)
        if (DateTime.utc(now.year, now.month - back) case final d)
          (d.year, d.month),
  };
  for (final player in [p.white, p.black]) {
    for (final (y, m) in months) {
      final url = Uri.https(
        'api.chess.com',
        '/pub/player/${player.toLowerCase()}/games/$y/${m.toString().padLeft(2, '0')}',
      );
      var games = archives[url];
      if (games == null) {
        final r = await client.get(url, headers: {'User-Agent': _userAgent});
        if (r.statusCode != 200 && r.statusCode != 404) {
          throw FormatException('chess.com answered ${r.statusCode} for $url');
        }
        games = r.statusCode == 404
            ? const []
            : (jsonDecode(r.body)['games'] as List)
                  .cast<Map<String, dynamic>>();
        archives[url] = games;
      }
      for (final g in games) {
        if ((g['url'] as String).endsWith('/${p.kind}/${p.id}')) return g;
      }
    }
  }
  throw FormatException(
    'game ${p.id} not found in the players\' archives '
    '(chess.com may not have published it yet)',
  );
}

Map<String, dynamic> _reference(
  ReviewPage p,
  Map<String, dynamic> g, {
  required bool suggested,
}) {
  if (g['rules'] != 'chess') {
    throw FormatException('not standard chess (${g['rules']})');
  }
  final acc = g['accuracies'] as Map<String, dynamic>?;
  if (acc == null) {
    throw const FormatException(
      'chess.com has no accuracies for this game yet',
    );
  }
  final pgn = PgnGame.parsePgn(g['pgn'] as String);
  final fen = pgn.headers['FEN'];
  if (fen != null && fen != Chess.initial.fen) {
    throw const FormatException(
      'game does not start from the initial position',
    );
  }
  final moves = [for (final n in pgn.moves.mainline()) n.san];
  // Check the moves are legal and complete.
  Position pos = Chess.initial;
  for (final san in moves) {
    final m = pos.parseSan(san);
    if (m == null) throw FormatException('illegal move $san in the PGN');
    pos = pos.play(m);
  }
  if (moves.length != p.labels.length) {
    throw FormatException(
      '${moves.length} moves but ${p.labels.length} labels: '
      'save the page again once the review has finished',
    );
  }
  final white = g['white'] as Map<String, dynamic>;
  final black = g['black'] as Map<String, dynamic>;
  return {
    'note':
        'chess.com Game Review labels from a review the user saved; '
        "'forced' is stored as best; chess.com's 'skills' and 'tricky' markers as null.",
    // Picked because our engine expected rare labels, so not a fair sample.
    if (suggested) 'suggested': true,
    'timeClass': g['time_class'],
    'result': pgn.headers['Result'],
    'whiteRating': white['rating'],
    'blackRating': black['rating'],
    'accuracy': {'white': acc['white'], 'black': acc['black']},
    'moves': moves,
    'labels': p.labels,
  };
}

File _nextFile() {
  for (var n = 1; ; n++) {
    final f = File('$_out/game${n.toString().padLeft(2, '0')}.json');
    if (!f.existsSync()) return f;
  }
}

/// Compact JSON: one line per field, the move and label lists on one line.
String _encode(Map<String, dynamic> ref) {
  final lines = [
    for (final e in ref.entries)
      '  ${jsonEncode(e.key)}: ${jsonEncode(e.value)}',
  ];
  return '{\n${lines.join(',\n')}\n}\n';
}
