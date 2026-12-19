import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'chesscom/models.dart';
import 'ui/debug/engine_debug_screen.dart';
import 'ui/games/games_screen.dart';
import 'ui/games/older_games.dart';
import 'ui/home/home_screen.dart';
import 'ui/review/review_screen.dart';
import 'ui/settings/about_screen.dart';
import 'ui/settings/settings_screen.dart';
import 'ui/theme/app_theme.dart';

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
    GoRoute(
      path: '/games/:username',
      builder: (_, state) =>
          GamesScreen(username: state.pathParameters['username']!),
    ),
    GoRoute(
      path: '/games/:username/months',
      builder: (_, state) =>
          MonthsScreen(username: state.pathParameters['username']!),
    ),
    GoRoute(
      path: '/games/:username/:year/:month',
      builder: (_, state) => MonthGamesScreen(
        username: state.pathParameters['username']!,
        month: ArchiveMonth(
          int.parse(state.pathParameters['year']!),
          int.parse(state.pathParameters['month']!),
        ),
      ),
    ),
    GoRoute(
      // The game is passed in `extra` as (ChessComGame, username).
      path: '/review/:gameId',
      builder: (_, state) {
        final (game, username) = state.extra! as (ChessComGame, String);
        return ReviewScreen(game: game, username: username);
      },
    ),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
    GoRoute(
      path: '/debug/engine',
      builder: (_, _) => const EngineDebugScreen(),
    ),
  ],
);

class ChessReviewApp extends StatelessWidget {
  const ChessReviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      // Placeholder name until M10. One dark theme: graphite and orange.
      title: 'Chess Review',
      theme: buildAppTheme(),
      themeMode: ThemeMode.dark,
      routerConfig: _router,
    );
  }
}
