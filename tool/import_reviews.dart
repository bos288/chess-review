/// Turns chess.com Game Review pages saved by hand into calibration
/// reference games (CLAUDE.md, "Calibration and testing").
///
///     dart run tool/import_reviews.dart
///
/// Reads every .html file in calibrgames/ (git ignores that folder). For each
/// page not imported before, it takes chess.com's label for every move from
/// the page's evaluation graph, then fetches the game itself (moves, ratings,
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
  final dir = Directory(_pages);
  if (!dir.existsSync()) {
    stderr.writeln('No $_pages/ folder: save review pages there first.');
    exit(1);
  }
  final indexFile = File(_index);
  final imported = indexFile.existsSync()
      ? (jsonDecode(indexFile.readAsStringSync()) as Map<String, dynamic>)
            .cast<String, String>()
      : <String, String>{};

  final pages =
      dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.html'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  final client = http.Client();
  var added = 0, failed = 0;
  try {
    for (final page in pages) {
      final name = page.uri.pathSegments.last;
      try {
        final p = _Page.parse(page.readAsStringSync());
        if (imported.containsKey(p.id)) {
          stdout.writeln('skip  $name (already ${imported[p.id]})');
          continue;
        }
        final game = await _findGame(client, p);
        final ref = _reference(p, game);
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

class _Page {
  _Page(
    this.white,
    this.black,
    this.kind,
    this.id,
    this.year,
    this.month,
    this.labels,
  );

  factory _Page.parse(String html) {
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
    final labels = <String?>[];
    for (final (_, l) in points) {
      if (!_labels.containsKey(l)) {
        throw FormatException('unknown chess.com label "$l"');
      }
      labels.add(_labels[l]);
    }
    return _Page(
      title.group(1)!,
      title.group(2)!,
      link.group(1)!,
      link.group(2)!,
      int.parse(date.group(1)!),
      int.parse(date.group(2)!),
      labels,
    );
  }

  final String white, black, kind, id;
  final int year, month;
  final List<String?> labels;
}

/// The game from a player's monthly archive: the page's month first, then
/// the month after (a game that ended after midnight on the last day).
Future<Map<String, dynamic>> _findGame(http.Client client, _Page p) async {
  final months = [
    (p.year, p.month),
    p.month == 12 ? (p.year + 1, 1) : (p.year, p.month + 1),
  ];
  for (final player in [p.white, p.black]) {
    for (final (y, m) in months) {
      final url = Uri.https(
        'api.chess.com',
        '/pub/player/${player.toLowerCase()}/games/$y/${m.toString().padLeft(2, '0')}',
      );
      final r = await client.get(url, headers: {'User-Agent': _userAgent});
      if (r.statusCode == 404) continue;
      if (r.statusCode != 200) {
        throw FormatException('chess.com answered ${r.statusCode} for $url');
      }
      final games = (jsonDecode(r.body)['games'] as List)
          .cast<Map<String, dynamic>>();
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

Map<String, dynamic> _reference(_Page p, Map<String, dynamic> g) {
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
        'chess.com Game Review labels from a review page saved by hand; '
        "'forced' is stored as best; chess.com's 'skills' and 'tricky' markers as null.",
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
