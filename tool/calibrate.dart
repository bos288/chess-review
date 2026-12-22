/// Collects chess.com reviews for tuning our move labels.
///
///     dart run tool/calibrate.dart find <player> [<player> ...] [--games=60]
///     dart run tool/calibrate.dart import
///
/// `find` scans the players' recent games for likely brilliant, great and
/// blunder moves and opens a page of links, which also holds the "Save
/// review" button (tool/review_button/button.js). `import` takes in every
/// review saved with it, runs our engine on the new games and writes the
/// comparison to build/calibration/report.md.
///
/// STOCKFISH overrides where the desktop engine is.
library;

import 'dart:io';

const _defaultStockfish =
    r'C:\Users\bobby\dev\stockfish\stockfish\stockfish-windows-x86-64-universal.exe';

Future<void> main(List<String> args) async {
  final stockfish = Platform.environment['STOCKFISH'] ?? _defaultStockfish;
  if (!File(stockfish).existsSync()) {
    stderr.writeln('No Stockfish at $stockfish (set STOCKFISH).');
    exit(1);
  }
  final players = args.skip(1).where((a) => !a.startsWith('--')).toList();
  final games = args
      .where((a) => a.startsWith('--games='))
      .map((a) => int.tryParse(a.substring(8)))
      .firstOrNull;
  switch (args.firstOrNull) {
    case 'find' when players.isNotEmpty:
      await _flutterTest('find_games_test.dart', {
        'STOCKFISH': stockfish,
        'PLAYERS': players.join(','),
        'GAMES': '${games ?? 60}',
      });
      final page = File('build/calibration/games_to_review.html').absolute.path;
      // Explorer only accepts backslashes.
      if (Platform.isWindows) {
        await Process.run('explorer', [page.replaceAll('/', r'\')]);
      }
    case 'import':
      // A file that can't be imported is reported; the others still count.
      final imported = await _run('dart', ['run', 'tool/import_reviews.dart']);
      await _flutterTest('record_engine_output_test.dart', {
        'STOCKFISH': stockfish,
      });
      await _flutterTest('reference_comparison_test.dart', {});
      _printSummary();
      exitCode = imported;
    default:
      stderr.writeln(
        'Usage: dart run tool/calibrate.dart find <player> ... [--games=60]\n'
        '       dart run tool/calibrate.dart import',
      );
      exitCode = 64;
  }
}

Future<void> _flutterTest(String file, Map<String, String> env) async {
  final code = await _run('flutter', [
    'test',
    'test/calibration/$file',
  ], env: env);
  if (code != 0) exit(code);
}

Future<int> _run(
  String command,
  List<String> args, {
  Map<String, String> env = const {},
}) async {
  final p = await Process.start(
    command,
    args,
    environment: env,
    runInShell: true, // flutter and dart are .bat files on Windows
    mode: ProcessStartMode.inheritStdio,
  );
  return p.exitCode;
}

/// The "All games" totals and label table from the report.
void _printSummary() {
  final report = File('build/calibration/report.md').readAsStringSync();
  final from = report.indexOf('## All games');
  if (from < 0) return;
  final to = report.indexOf('Rows chess.com', from);
  stdout.writeln('\n${report.substring(from, to < 0 ? null : to)}');
  stdout.writeln('Full report: build/calibration/report.md');
}
