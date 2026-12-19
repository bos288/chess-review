import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/debug/engine_debug_screen.dart';
import 'ui/games/games_screen.dart';
import 'ui/home/home_screen.dart';

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
    GoRoute(
      path: '/games/:username',
      builder: (_, state) =>
          GamesScreen(username: state.pathParameters['username']!),
    ),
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
      // Placeholder name and colours until M10.
      title: 'Chess Review',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF3B6EA8)),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF3B6EA8),
        brightness: Brightness.dark,
      ),
      routerConfig: _router,
    );
  }
}
