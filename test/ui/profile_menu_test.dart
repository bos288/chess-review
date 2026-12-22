import 'package:chess_review/ui/games/profile_menu.dart';
import 'package:chess_review/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  ProfileMenuItem? picked;

  Future<void> open(WidgetTester tester, {String? mine}) async {
    picked = null;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                picked = await showProfileMenu(context, mine: mine),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('own profile: every item can be reached and picked', (
    tester,
  ) async {
    for (final (label, item) in [
      ('Older games', ProfileMenuItem.months),
      ('Find a game by link', ProfileMenuItem.link),
      ('Analyse from PGN', ProfileMenuItem.paste),
      ('Settings', ProfileMenuItem.settings),
      ('Change account', ProfileMenuItem.changeAccount),
      ('About', ProfileMenuItem.about),
    ]) {
      await open(tester, mine: 'corvin_ash');
      expect(find.text('Now corvin_ash'), findsOneWidget);
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(picked, item);
      expect(find.text(label), findsNothing); // the sheet closed
    }
  });

  testWidgets('another player: only the ways to find a game', (tester) async {
    await open(tester);
    expect(find.text('Older games'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Change account'), findsNothing);
  });
}
