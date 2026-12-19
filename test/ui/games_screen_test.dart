import 'dart:io';

import 'package:chess_review/data/database.dart';
import 'package:chess_review/providers.dart';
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
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        httpClientProvider.overrideWithValue(client),
      ],
      child: const MaterialApp(home: GamesScreen(username: 'Hikaru')),
    ));
    // Real async work (SQLite, mock HTTP) needs runAsync.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
  }

  testWidgets('lists games with opponent, result and opening', (tester) async {
    await pump(tester, MockClient((r) async {
      if (r.url.path.endsWith('/archives')) {
        return http.Response(
            '{"archives":["https://api.chess.com/pub/player/hikaru/games/2024/01"]}',
            200);
      }
      return http.Response(month, 200);
    }));

    expect(find.byType(GameTile), findsNWidgets(3));
    expect(find.textContaining('Closed Sicilian Defense'), findsOneWidget);
    expect(find.text('Blitz'), findsOneWidget); // filter chip
  });

  testWidgets('unknown user message', (tester) async {
    await pump(tester, MockClient((_) async => http.Response('', 404)));
    expect(find.textContaining('No chess.com player'), findsOneWidget);
  });
}
