/// Finds games likely to hold brilliant, great and blunder moves, so the
/// user reviews those on chess.com instead of random ones. Run it through
/// `dart run tool/calibrate.dart find <player> ...`.
///
/// It takes recent games from the public archives, analyses them quickly
/// with desktop Stockfish, labels them with looser rules than the app's (to
/// also suggest moves the app would miss), and writes a page of links with
/// the "Save review" button. Games already imported or scanned are left out,
/// so each run looks at new ones; calibrgames/scanned.json remembers them.
///
///     PLAYERS=a,b   whose games            GAMES=60   how many to scan
///     CHECK=1       instead, score the suggestions on the reference games
library;

import 'dart:convert';
import 'dart:io';

import 'package:chess_review/analysis/classifier.dart';
import 'package:chess_review/analysis/game_analyzer.dart';
import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/game_review.dart';
import 'package:chess_review/analysis/openings.dart';
import 'package:chess_review/analysis/thresholds.dart';
import 'package:chess_review/chesscom/chesscom_api.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/repositories/analysis_store.dart';
import 'package:chess_review/engine/engine_config.dart';
import 'package:chess_review/engine/uci_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'desktop_engine.dart';
import 'reference.dart';

/// A tenth of the app's budget: good enough to pick games.
const _settings = EngineSettings(
  engineId: engineId,
  nnueName: nnueName,
  nodeBudget: 100000,
  secondPassNodeBudget: 100000,
);

/// Looser than the app on purpose: a wrong suggestion costs a click.
/// Brilliant here is any sacrifice that stays clearly winning, even when it
/// gives some of the advantage back: with the recorded engine output that
/// finds 8 of chess.com's 10 brilliants in 74 games, 1 in 5 right.
const _loose = ReviewTuning(
  greatGap: 0.10,
  mistakeLoss: 0.20,
  brilliantStrict: false,
  brilliantWinAfter: 0.85,
  brilliantLoss: 0.12,
);

const _wanted = [MoveLabel.brilliant, MoveLabel.great, MoveLabel.blunder];
const _monthsBack = 6;
const _minPlies = 20;
const _userAgent =
    'ChessReview/0.1 (open-source game review app; calibration import)';

final _scanned = File('calibrgames/scanned.json');
final _imported = File('calibrgames/imported.json');
final _page = File('build/calibration/games_to_review.html');

Map<String, dynamic> _read(File f) => f.existsSync()
    ? jsonDecode(f.readAsStringSync()) as Map<String, dynamic>
    : {};

void main() {
  final env = Platform.environment;
  final stockfish = env['STOCKFISH'];
  final players = [
    for (final p in (env['PLAYERS'] ?? '').split(','))
      if (p.trim().isNotEmpty) p.trim(),
  ];
  final count = int.parse(env['GAMES'] ?? '60');
  final check = env['CHECK'] == '1';

  test(
    'find games',
    () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final book = OpeningBook.parse(
        File('assets/openings/openings.tsv').readAsStringSync(),
      );
      if (check) {
        await _check(stockfish!, book);
        return;
      }
      final scanned = _read(_scanned);
      final games = await _newGames(players, count, {
        ..._read(_imported).keys,
        ...scanned.keys,
      });
      stdout.writeln('Scanning ${games.length} games');
      var done = 0;
      await inParallel(games, (g) async {
        final review = await _review(
          g,
          stockfish!,
          book,
          g.white.rating,
          g.black.rating,
        );
        final sans = GamePositions.fromPgn(g.pgn).sans;
        scanned[g.number] = {
          'url': g.url,
          'white': '${g.white.username} (${g.white.rating})',
          'black': '${g.black.username} (${g.black.rating})',
          'date': g.endTime.toIso8601String().substring(0, 10),
          'timeClass': g.timeClass.name,
          'reviewed': g.accuracyWhite != null,
          'picks': [
            for (final m in review.moves.nonNulls)
              if (_wanted.contains(m.label))
                {
                  'move':
                      '${m.ply ~/ 2 + 1}${m.white ? '.' : '...'} ${sans[m.ply]}',
                  'label': m.label.name,
                },
          ],
        };
        // Saved as it goes, so an interrupted scan isn't lost.
        _scanned
          ..createSync(recursive: true)
          ..writeAsStringSync(jsonEncode(scanned));
        if (++done % 10 == 0 || done == games.length) {
          stdout.writeln('$done/${games.length}');
        }
      });
      final listed = _writePage(scanned, _read(_imported).keys.toSet());
      stdout.writeln('$listed games to review: ${_page.absolute.path}');
    },
    skip: stockfish == null || (players.isEmpty && !check)
        ? 'run through tool/calibrate.dart find'
        : false,
    timeout: Timeout.none,
  );
}

/// The newest games not seen before, shared evenly between [players]. Games
/// with accuracies come first: someone already reviewed them on chess.com.
Future<List<ChessComGame>> _newGames(
  List<String> players,
  int count,
  Set<String> seen,
) async {
  final client = http.Client();
  final api = ChessComApi(client, userAgent: _userAgent);
  final out = <ChessComGame>[];
  try {
    for (final player in players) {
      final share = (count / players.length).ceil();
      final found = <ChessComGame>[];
      final months = (await api.archives(player)).reversed.take(_monthsBack);
      for (final month in months) {
        if (found.length >= share) break;
        final (games, _) = await api.monthGames(player, month);
        for (final g in games) {
          if (!g.isStandardChess || g.pgn.contains('[SetUp "1"]')) continue;
          if (GamePositions.fromPgn(g.pgn).plyCount < _minPlies) continue;
          if (seen.add(g.number)) found.add(g);
        }
      }
      found.sort((a, b) {
        final ra = a.accuracyWhite != null, rb = b.accuracyWhite != null;
        return ra != rb ? (ra ? -1 : 1) : b.endTime.compareTo(a.endTime);
      });
      out.addAll(found.take(share));
    }
  } finally {
    client.close();
  }
  return out;
}

Future<GameReview> _review(
  ChessComGame game,
  String stockfish,
  OpeningBook book,
  int white,
  int black,
) async {
  final db = AppDatabase(NativeDatabase.memory());
  final engine = UciEngine(await DesktopStockfish.start(stockfish));
  try {
    await engine.configure(threads: 1);
    final store = AnalysisStore(db);
    await GameAnalyzer(
      store,
      settings: _settings,
    ).run(game, engine, username: 'white').drain<void>();
    return reviewGame(
      GamePositions.fromPgn(game.pgn),
      await store.positions(game.id),
      book,
      whiteRating: white == 0 ? null : white,
      blackRating: black == 0 ? null : black,
      tuning: _loose,
    );
  } finally {
    await engine.dispose();
    await db.close();
  }
}

int _writePage(Map<String, dynamic> scanned, Set<String> imported) {
  int n(Map<String, dynamic> g, String label) =>
      (g['picks'] as List).where((p) => p['label'] == label).length;
  // Brilliants are what the set lacks most.
  int score(Map<String, dynamic> g) =>
      5 * n(g, 'brilliant') + n(g, 'great') + n(g, 'blunder');
  final games = [
    for (final e in scanned.entries)
      if (!imported.contains(e.key) && (e.value['picks'] as List).isNotEmpty)
        e.value as Map<String, dynamic>,
  ]..sort((a, b) => score(b).compareTo(score(a)));

  final esc = const HtmlEscape().convert;
  final button = Uri.encodeComponent(
    File('tool/review_button/button.js').readAsStringSync(),
  );
  final rows = StringBuffer();
  for (final g in games) {
    final url = (g['url'] as String).replaceFirst('/game/', '/analysis/game/');
    rows.writeln(
      '<li><a href="${esc('$url/review')}" target="_blank" rel="noopener">'
      '${esc('${g['white']} – ${g['black']}')}</a> '
      '<small>${esc('${g['date']}, ${g['timeClass']}')}'
      '${g['reviewed'] == true ? ', already reviewed on chess.com' : ''}'
      '</small><br>'
      '${[for (final l in _wanted)
        for (final p in g['picks'] as List)
          if (p['label'] == l.name) '<span class="${l.name}">${esc('${p['move']}')} ${l.name}</span>'].join(' ')}'
      '</li>',
    );
  }
  _page
    ..createSync(recursive: true)
    ..writeAsStringSync('''
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>Games to review</title>
<meta name="viewport" content="width=device-width">
<style>
:root { color-scheme: light dark; }
body { font: 16px/1.5 system-ui, sans-serif; max-width: 46rem; margin: 2rem auto; padding: 0 1rem; }
.button { display: inline-block; padding: .5rem 1rem; border-radius: .4rem; background: #c2510c; color: #fff; text-decoration: none; font-weight: 600; }
li { margin: 0 0 1rem; }
span { display: inline-block; margin: .15rem .3rem .15rem 0; padding: 0 .5rem; border: 1px solid currentColor; border-radius: .3rem; font-size: .85rem; }
.brilliant { font-weight: 700; border-width: 2px; }
a:visited:not(.button) { opacity: .6; }
</style></head><body>
<h1>Games to review</h1>
<ol>
<li>Once only: drag this to your bookmarks bar (Ctrl+Shift+B shows it): <a class="button" href="javascript:$button">Save review</a></li>
<li>Open a game below, let chess.com finish its review, then click <b>Save review</b> in the bookmarks bar.</li>
<li>When you have saved some, run <code>dart run tool/calibrate.dart import</code>.</li>
</ol>
<h2>${games.length} games, best first</h2>
<p>The moves are our guesses. chess.com may label them differently, and those games are just as useful.</p>
<ol>
$rows</ol>
</body></html>
''');
  return games.length;
}

/// How good the suggestions are: scans the reference games the same way and
/// compares with chess.com's labels.
Future<void> _check(String stockfish, OpeningBook book) async {
  final refs = ReferenceGame.all();
  final theirs = <String, int>{},
      ours = <String, int>{},
      both = <String, int>{};
  void add(Map<String, int> m, String k) => m[k] = (m[k] ?? 0) + 1;
  await inParallel(refs, (ref) async {
    final r = await _review(
      ref.game,
      stockfish,
      book,
      ref.ratings.$1,
      ref.ratings.$2,
    );
    for (var p = 0; p < ref.moves.length; p++) {
      final a = ref.labels[p], b = r.moves[p]?.label.name;
      if (a == null || b == null) continue;
      add(theirs, a);
      add(ours, b);
      if (a == b) add(both, a);
    }
  });
  for (final l in _wanted) {
    final k = l.name;
    stdout.writeln(
      '$k: chess.com ${theirs[k] ?? 0}, suggested ${ours[k] ?? 0}, '
      'right ${both[k] ?? 0}',
    );
  }
}
