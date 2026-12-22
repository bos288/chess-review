import 'dart:math' as math;

import 'package:chess_review/analysis/classifier.dart';
import 'package:chess_review/app.dart';
import 'package:chess_review/data/settings_store.dart';
import 'package:chess_review/providers.dart';
import 'package:chess_review/ui/home/home_screen.dart';
import 'package:chess_review/ui/review/move_labels.dart';
import 'package:chess_review/ui/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  for (final c in [AppColors.dark, AppColors.light]) {
    test('${c.brightness.name}: text reads on every surface it is used on', () {
      final pairs = {
        for (final surface in [c.page, c.card, c.raised])
          for (final text in [c.text, c.textSecondary]) (text, surface),
        for (final surface in [c.page, c.card])
          for (final text in [
            c.textMuted,
            c.accentText,
            c.positive,
            c.negative,
          ])
            (text, surface),
        (c.onAccent, c.accent),
        (c.onEvalLight, c.evalLight),
        (c.onEvalLightMuted, c.evalLight),
        (c.onEvalDark, c.evalDark),
        (c.onEvalDarkMuted, c.evalDark),
        for (final l in MoveLabel.values)
          for (final surface in [c.page, c.raised])
            (legibleOn(l.color, surface), surface),
      };
      for (final (text, surface) in pairs) {
        expect(
          contrast(text, surface),
          greaterThanOrEqualTo(4.5),
          reason: '$text on $surface',
        );
      }
    });
  }

  testWidgets('the app follows the phone unless a theme is chosen', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    var mode = AppThemeMode.system;
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith((_) async => AppSettings(themeMode: mode)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ChessReviewApp(),
      ),
    );
    await tester.pumpAndSettle();
    AppColors shown() => tester.element(find.byType(WelcomeScreen)).colors;
    expect(shown().page, AppColors.light.page);

    for (final (choice, colors) in [
      (AppThemeMode.dark, AppColors.dark),
      (AppThemeMode.light, AppColors.light),
    ]) {
      mode = choice;
      container.invalidate(settingsProvider);
      await tester.pumpAndSettle();
      expect(shown().page, colors.page);
    }
  });
}
