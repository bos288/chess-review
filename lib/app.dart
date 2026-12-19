import 'package:material_ui/material_ui.dart';

import 'ui/debug/engine_debug_screen.dart';

class ChessReviewApp extends StatelessWidget {
  const ChessReviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Placeholder name and colours until M10.
      title: 'Chess Review',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF3B6EA8)),
      // Until the game list exists (M3), the app opens on the engine test.
      home: const EngineDebugScreen(),
    );
  }
}
