import 'dart:io';

import 'package:chess_review/data/database.dart';
import 'package:chess_review/providers.dart';
import 'package:chess_review/ui/games/game_list.dart';
import 'package:chess_review/ui/games/games_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final month = File('test/fixtures/month_2024_01.json').readAsStringSync();

  Future<void> pump(WidgetTester tester, MockClient client) async {
    // A phone-sized screen, so the header and all the games fit.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      // Dispose the providers first, then close the database outside the
      // test's fake clock (drift needs real async to shut down).
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(client),
          // A live drift stream never settles under the fake clock; the
          // analysed mark isn't what these tests check.
          completeAnalysesProvider.overrideWith(
            (_) => Stream.value({'97872578329'}),
          ),
        ],
        child: const MaterialApp(home: GamesScreen(username: 'Hikaru')),
      ),
    );
    // Real async work (SQLite, mock HTTP) needs runAsync.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
  }

  testWidgets('lists games with opponent, result and opening', (tester) async {
    await pump(
      tester,
      MockClient((r) async {
        if (r.url.path.endsWith('/archives')) {
          return http.Response(
            '{"archives":["https://api.chess.com/pub/player/hikaru/games/2024/01"]}',
            200,
          );
        }
        return http.Response(month, 200);
      }),
    );

    expect(find.byType(GameTile), findsNWidgets(3));
    expect(find.textContaining('Closed Sicilian Defense'), findsOneWidget);
    expect(find.text('Blitz'), findsOneWidget); // rating tab
    // The player header: name and current rating from the latest game.
    expect(find.text('Hikaru'), findsOneWidget);
    expect(find.text('3238'), findsOneWidget);
    await tester.pump(); // the analysed-ids stream delivers after a frame
    expect(
      find.byIcon(Icons.check_rounded),
      findsOneWidget,
    ); // analysed mark
  });

  testWidgets('unknown user message', (tester) async {
    await pump(tester, MockClient((_) async => http.Response('', 404)));
    expect(find.textContaining('No chess.com player'), findsOneWidget);
  });
}
