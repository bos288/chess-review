import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/settings_store.dart';
import 'package:chess_review/providers.dart';
import 'package:chess_review/ui/home/home_screen.dart';
import 'package:chess_review/ui/search/search_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<AppDatabase> pump(
    WidgetTester tester,
    Widget home,
    MockClient client, {
    List<String> recent = const [],
  }) async {
    // A phone-sized screen, so the whole welcome form fits.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    });
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => home),
        GoRoute(
          path: '/games/:u',
          builder: (_, s) => Text('profile ${s.pathParameters['u']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(client),
          recentUsersProvider.overrideWith((_) async => recent),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    return db;
  }

  /// Lets real async work (SQLite, mock HTTP) and the fake clock (the
  /// request queue's spacing, animations) both move on.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  testWidgets('welcome: an unknown username is refused', (tester) async {
    await pump(
      tester,
      const WelcomeScreen(),
      MockClient((_) async => http.Response('', 404)),
    );
    await tester.enterText(find.byType(TextField), 'nobody_here');
    await tester.pump(const Duration(seconds: 1)); // the entrance
    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect(find.textContaining('no chess.com player'), findsOneWidget);
  });

  testWidgets('welcome: a real username is saved and opens the profile', (
    tester,
  ) async {
    final db = await pump(
      tester,
      const WelcomeScreen(),
      MockClient((_) async => http.Response('{"archives":[]}', 200)),
    );
    await tester.enterText(find.byType(TextField), 'Bbk911');
    await tester.pump(const Duration(seconds: 1)); // the entrance
    await tester.tap(find.text('Continue'));
    await settle(tester);
    await settle(tester);
    expect(find.text('profile Bbk911'), findsOneWidget);
    final saved = await tester.runAsync(
      () async => (await SettingsStore(db).load()).myUsername,
    );
    expect(saved, 'Bbk911');
  });

  testWidgets('search suggests known players and checks the typed name', (
    tester,
  ) async {
    await pump(
      tester,
      const SearchScreen(),
      MockClient((r) async {
        if (r.url.path.endsWith('/player/hikaru')) {
          return http.Response(
            '{"title":"GM","country":"https://api.chess.com/pub/country/US"}',
            200,
          );
        }
        return http.Response('', 404);
      }),
      recent: ['Hikaru', 'MagnusCarlsen', 'hikaru_fan'],
    );
    await tester.enterText(find.byType(TextField), 'hika');
    await tester.pump();
    // Known names containing what's typed; the others are gone.
    expect(find.text('Hikaru'), findsOneWidget);
    expect(find.text('hikaru_fan'), findsOneWidget);
    expect(find.text('MagnusCarlsen'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nosuchplayer');
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    expect(find.text('No player called nosuchplayer'), findsOneWidget);
  });
}
