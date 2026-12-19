import 'dart:io';

import 'package:chess_review/chesscom/chesscom_api.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/providers.dart';
import 'package:chess_review/ui/games/games_screen.dart';
import 'package:chess_review/ui/games/older_games.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final games =
      parseMonthGames(File('test/fixtures/month_2024_01.json').readAsStringSync());

  testWidgets('a month\'s games, filtered by opponent', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        monthGamesProvider.overrideWith((ref, key) async => games),
        completeAnalysesProvider.overrideWith((_) => Stream.value(<String>{})),
      ],
      child: const MaterialApp(
        home: MonthGamesScreen(username: 'Hikaru', month: ArchiveMonth(2024, 1)),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('January 2024'), findsOneWidget);
    expect(find.byType(GameTile), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'gravity');
    await tester.pumpAndSettle();
    expect(find.byType(GameTile), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.pumpAndSettle();
    expect(find.text('No games match.'), findsOneWidget);
  });
}
