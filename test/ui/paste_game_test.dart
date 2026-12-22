import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/providers.dart';
import 'package:chess_review/ui/games/paste_game_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the steps are the iPhone ones, with a hint on Android', (
    tester,
  ) async {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(platform),
          overrides: [
            pastedGamesProvider.overrideWith((_) => Stream.value(const [])),
            completeAnalysesProvider.overrideWith((_) => Stream.value({})),
          ],
          child: MaterialApp(
            theme: ThemeData(platform: platform),
            home: const PasteGameScreen(username: 'bob_1'),
          ),
        ),
      );
      expect(find.text('Tap Copy.'), findsOneWidget);
      expect(
        find.textContaining('Export PGN'),
        platform == TargetPlatform.android ? findsOneWidget : findsNothing,
      );
    }
  });

  (ChessComGame, String)? opened;

  Future<void> pump(WidgetTester tester, String? clipboard) async {
    opened = null;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData' && clipboard != null
          ? {'text': clipboard}
          : null,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pastedGamesProvider.overrideWith((_) => Stream.value(const [])),
          completeAnalysesProvider.overrideWith((_) => Stream.value({})),
        ],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const PasteGameScreen(username: 'bob_1'),
              ),
              GoRoute(
                path: '/review/:id',
                builder: (_, s) {
                  opened = s.extra! as (ChessComGame, String);
                  return const Text('review');
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paste and analyse'));
    await tester.pumpAndSettle();
  }

  testWidgets('one tap analyses the copied PGN from the user\'s side', (
    tester,
  ) async {
    await pump(
      tester,
      '[White "Ann"]\n[Black "Bob_1"]\n[Result "0-1"]\n\n1. f3 e5 0-1',
    );
    expect(find.text('review'), findsOneWidget);
    expect(opened!.$1.playedWhite(opened!.$2), isFalse);
  });

  testWidgets('someone else\'s game is shown from White\'s side', (
    tester,
  ) async {
    await pump(tester, '[White "Ann"]\n[Black "Cy"]\n\n1. f3 e5 0-1');
    expect(opened!.$1.playedWhite(opened!.$2), isTrue);
  });

  testWidgets('nothing or the wrong thing copied is explained', (tester) async {
    await pump(tester, null);
    expect(find.textContaining('Nothing copied'), findsOneWidget);
    await pump(tester, 'hello');
    expect(find.textContaining('No moves found'), findsOneWidget);
    expect(opened, isNull);
  });
}
