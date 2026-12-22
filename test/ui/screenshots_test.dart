/// Renders the app's screens with sample data to build/screenshots/*.png, to
/// judge the design without a device. Only runs when asked:
///
///     SCREENSHOTS=1 flutter test test/ui/screenshots_test.dart
///
/// Flag emoji are missing from the pictures: the test engine has no emoji font.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/game_review.dart';
import 'package:chess_review/analysis/openings.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/repositories/archive_repository.dart';
import 'package:chess_review/data/settings_store.dart';
import 'package:chess_review/data/storage_manager.dart';
import 'package:chess_review/providers.dart';
import 'package:chess_review/ui/games/games_screen.dart';
import 'package:chess_review/ui/games/older_games.dart';
import 'package:chess_review/ui/games/paste_game_screen.dart';
import 'package:chess_review/ui/home/home_screen.dart';
import 'package:chess_review/ui/review/review_view.dart';
import 'package:chess_review/ui/search/search_screen.dart';
import 'package:chess_review/ui/settings/about_screen.dart';
import 'package:chess_review/ui/settings/settings_screen.dart';
import 'package:chess_review/ui/theme/app_theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../calibration/reference.dart';

const _me = 'corvin_ash';
const _opponents = [
  'rookhollow', 'Marta_Lind', 'tempo_thief', 'oskar1987', 'QuietBishop', //
  'nadia_k', 'longdiagonal_player', 'pawnstorm44', 'Ilse-V',
];
const _openings = [
  'Italian-Game-Two-Knights-Defense',
  'Sicilian-Defense-Alapin-Variation',
  'Caro-Kann-Defense-Advance-Variation',
  'Queens-Pawn-Opening-Accelerated-London-System',
  'Scandinavian-Defense-Mieses-Kotrc-Variation',
];

/// Sample games: the reference games' moves with made-up players and dates.
List<ChessComGame> _sampleGames() {
  final refs = ReferenceGame.all();
  final now = DateTime.now().toUtc();
  final ratings = {'blitz': 1204, 'rapid': 1342};
  final games = <ChessComGame>[];
  for (var i = 0; i < refs.length; i++) {
    final asWhite = i % 3 != 1;
    final outcome = const [1, 1, 0, 1, 2, 0, 1, 0, 0, 1][i % 10];
    final kind = i % 4 == 3 ? 'rapid' : 'blitz';
    final rating = ratings[kind]!;
    // Going back in time undoes each result.
    ratings[kind] = rating - const [-8, 8, 0][outcome] - (i % 3);
    final lost = const ['resigned', 'checkmated', 'timeout'][i % 3];
    Map<String, Object> player(bool me) => {
      'username': me ? _me : _opponents[i % _opponents.length],
      'rating': me ? rating : rating + (i * 37) % 90 - 40,
      'result': outcome == 2
          ? 'repetition'
          : (outcome == 1) == me
          ? 'win'
          : lost,
    };
    games.add(
      ChessComGame.fromJson({
        'url': 'https://www.chess.com/game/live/$i',
        'pgn': refs[i].pgn,
        'fen': GamePositions.fromPgn(refs[i].pgn).fens.last,
        'rules': 'chess',
        'time_class': kind,
        'time_control': kind == 'blitz' ? '180+2' : '600',
        'end_time':
            now.subtract(Duration(hours: i * 7)).millisecondsSinceEpoch ~/ 1000,
        'eco':
            'https://www.chess.com/openings/${_openings[i % _openings.length]}',
        'white': player(asWhite),
        'black': player(!asWhite),
      }),
    );
  }
  return games;
}

class _Storage implements StorageManager {
  @override
  Future<StorageUsage> usage() async =>
      const StorageUsage(archiveBytes: 38 << 20, analysisBytes: 21 << 20);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<void> _loadFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(f['family'] as String);
    for (final font in f['fonts'] as List) {
      loader.addFont(rootBundle.load((font as Map)['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  final on = Platform.environment['SCREENSHOTS'] == '1';
  final boundary = GlobalKey();
  final games = on ? _sampleGames() : const <ChessComGame>[];

  setUpAll(() async {
    if (on) await _loadFonts();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      // Asset images decode in real time.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump(const Duration(milliseconds: 600));
    }
  }

  void shotIn(
    AppColors colors,
    String name,
    Widget Function() screen, {
    Future<void> Function(WidgetTester)? then,
    required Size size,
    bool loading = false,
  }) {
    // Never completes: the screen stays as it is while loading.
    Future<T> or<T>(T value) =>
        loading ? Completer<T>().future : Future.value(value);
    testWidgets(name, skip: !on, (tester) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      tester.view.padding = const FakeViewPadding(top: 64, bottom: 40);
      addTearDown(tester.view.reset);
      debugDisableShadows = false;
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            overrides: [
              settingsProvider.overrideWith(
                (_) => or(const AppSettings(myUsername: _me)),
              ),
              recentGamesProvider.overrideWith(
                (_, _) => or(RecentGames(games: games, offline: false)),
              ),
              monthGamesProvider.overrideWith((_, _) => or(games)),
              completeAnalysesProvider.overrideWith(
                (_) => Stream.value({'0', '2', '3'}),
              ),
              recentUsersProvider.overrideWith(
                (_) async => ['tempo_thief', 'Marta_Lind'],
              ),
              archiveMonthsProvider.overrideWith(
                (_, _) => or([
                  for (var m = 12; m > 0; m--) ArchiveMonth(2026, m),
                  for (final m in [12, 11, 9, 8, 5, 3]) ArchiveMonth(2025, m),
                  const ArchiveMonth(2024, 11),
                ]),
              ),
              pastedGamesProvider.overrideWith(
                (_) => Stream.value([(games[1], _me)]),
              ),
              storageManagerProvider.overrideWithValue(_Storage()),
              engineSpeedProvider.overrideWith((_) async => 850000),
              profileProvider.overrideWith(
                (_, name) async => PlayerProfile(
                  username: name,
                  title: name == 'marta_lind' ? 'WFM' : null,
                ),
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildAppTheme(colors),
              home: screen(),
            ),
          ),
        ),
      );
      await settle(tester);
      if (then != null) {
        await then(tester);
        await settle(tester);
      }
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/screenshots/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
      debugDisableShadows = true;
    });
  }

  /// Each screen in both themes: name.png (dark) and name_light.png.
  void shot(
    String name,
    Widget Function() screen, {
    Future<void> Function(WidgetTester)? then,
    Size size = const Size(393, 852),
    bool loading = false,
  }) {
    for (final (colors, suffix) in [
      (AppColors.dark, ''),
      (AppColors.light, '_light'),
    ]) {
      shotIn(
        colors,
        '$name$suffix',
        screen,
        then: then,
        size: size,
        loading: loading,
      );
    }
  }

  Widget review({bool analysed = true}) {
    final ref = ReferenceGame.all().firstWhere((r) => r.name == 'game05');
    final positions = GamePositions.fromPgn(ref.pgn);
    final evals = ref.loadEvals()!;
    return Scaffold(
      appBar: AppBar(title: Text(_opponents.first)),
      body: ReviewView(
        game: games.first,
        positions: positions,
        evals: {
          if (analysed)
            for (final PositionEval e in evals) e.ply: e,
        },
        review: analysed
            ? reviewGame(positions, evals, OpeningBook.empty)
            : null,
        userIsWhite: true,
      ),
    );
  }

  shot('welcome', () => const WelcomeScreen());
  shot('profile', () => const GamesScreen(username: _me));
  shot(
    'profile_small',
    () => const GamesScreen(username: _me),
    size: const Size(340, 640),
  );
  shot(
    'profile_scrolled',
    () => const GamesScreen(username: _me),
    then: (t) => t.drag(find.byType(CustomScrollView), const Offset(0, -700)),
  );
  shot(
    'menu',
    () => const GamesScreen(username: _me),
    then: (t) => t.tap(find.byTooltip('Menu')),
  );
  shot(
    'menu_small',
    () => const GamesScreen(username: _me),
    then: (t) => t.tap(find.byTooltip('Menu')),
    size: const Size(340, 480),
  );
  shot('search', () => const SearchScreen());
  shot('paste', () => const PasteGameScreen(username: _me));
  shot('months', () => const MonthsScreen(username: _me));
  shot(
    'month',
    () => const MonthGamesScreen(username: _me, month: ArchiveMonth(2026, 11)),
  );
  shot('settings', () => const SettingsScreen());
  shot('about', () => const AboutScreen());
  shot('summary', review);
  shot('loading_summary', () => review(analysed: false));
  shot(
    'loading_profile',
    () => const GamesScreen(username: _me),
    loading: true,
  );
  shot(
    'loading_months',
    () => const MonthsScreen(username: _me),
    loading: true,
  );
  shot(
    'loading_month',
    () => const MonthGamesScreen(username: _me, month: ArchiveMonth(2026, 11)),
    loading: true,
  );
  shot('loading_settings', () => const SettingsScreen(), loading: true);
  shot(
    'board',
    review,
    then: (t) async {
      await t.tap(find.text('Start review'));
      await settle(t);
      for (var i = 0; i < 12; i++) {
        await t.tap(find.byTooltip('Next move'));
        await t.pump(const Duration(milliseconds: 300));
      }
    },
  );
  shot(
    'board_captures',
    review,
    then: (t) async {
      await t.tap(find.text('Start review'));
      await settle(t);
      for (var i = 0; i < 44; i++) {
        await t.tap(find.byTooltip('Next move'));
        await t.pump(const Duration(milliseconds: 300));
      }
    },
  );
}
