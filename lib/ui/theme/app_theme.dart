/// The app's look: near-black graphite surfaces, one ember-orange accent,
/// a slate board, and one easing curve for all motion.
///
/// Our own palette and board (CLAUDE.md): never chess.com's colours.
library;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:material_ui/material_ui.dart';

/// Colours. Surfaces and text come from one graphite ramp; the accent is
/// used rarely (primary action, selection, the position marker).
abstract final class AppColors {
  static const deepest = Color(0xFF0F0F10);
  static const page = Color(0xFF141415);
  static const card = Color(0xFF1B1B1D);
  static const raised = Color(0xFF252527);
  static const raisedHigh = Color(0xFF2F2F32);
  static const hairline = Color(0x14EDEDED); // primary text at 8%

  static const text = Color(0xFFEDEDED);
  static const textSecondary = Color(0xFFA1A1A6);
  static const textMuted = Color(0xFF85858B);

  static const accent = Color(0xFFF5841F);
  static const onAccent = Color(0xFF141415);

  static const positive = Color(0xFF4CC38A);
  static const negative = Color(0xFFE5484D);

  /// White's and Black's sides of the eval bar and graph.
  static const evalLight = Color(0xFFE9E7E3);
  static const evalDark = Color(0xFF2A2A2D);
}

/// The one easing curve, cubic-bezier(0.22, 1, 0.36, 1).
const appCurve = Curves.easeOutQuint;

abstract final class AppDurations {
  static const press = Duration(milliseconds: 150);
  static const swap = Duration(milliseconds: 220);
  static const enter = Duration(milliseconds: 400);
  static const stagger = Duration(milliseconds: 45);
}

const _slateLight = Color(0xFFD5D2CC);
const _slateDark = Color(0xFF7D7871);

/// Our board: warm slate squares, an orange last-move tint.
const slateBoard = ChessboardColorScheme(
  lightSquare: _slateLight,
  darkSquare: _slateDark,
  background: SolidColorChessboardBackground(
    lightSquare: _slateLight,
    darkSquare: _slateDark,
  ),
  whiteCoordBackground: SolidColorChessboardBackground(
    lightSquare: _slateLight,
    darkSquare: _slateDark,
    coordinates: true,
  ),
  blackCoordBackground: SolidColorChessboardBackground(
    lightSquare: _slateLight,
    darkSquare: _slateDark,
    coordinates: true,
    orientation: Side.black,
  ),
  lastMove: HighlightDetails(solidColor: Color(0x66F5841F)),
  selected: HighlightDetails(solidColor: Color(0x55F5841F)),
  validMoves: Color(0x40141415),
  validPremoves: Color(0x40141415),
);

/// Tabular figures, for every number that sits in a column or changes.
const tabular = [FontFeature.tabularFigures()];

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    secondary: AppColors.accent,
    onSecondary: AppColors.onAccent,
    primaryContainer: AppColors.raisedHigh,
    onPrimaryContainer: AppColors.text,
    secondaryContainer: AppColors.raisedHigh,
    onSecondaryContainer: AppColors.text,
    surface: AppColors.page,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainerLowest: AppColors.deepest,
    surfaceContainerLow: AppColors.card,
    surfaceContainer: AppColors.card,
    surfaceContainerHigh: AppColors.raised,
    surfaceContainerHighest: AppColors.raisedHigh,
    outline: AppColors.textMuted,
    outlineVariant: AppColors.hairline,
    error: AppColors.negative,
    onError: AppColors.text,
  );

  final base = ThemeData(brightness: Brightness.dark, colorScheme: scheme);
  final text = base.textTheme.apply(
    bodyColor: AppColors.text,
    displayColor: AppColors.text,
  );
  final textTheme = text.copyWith(
    headlineSmall: text.headlineSmall?.copyWith(
      fontSize: 26,
      height: 1.15,
      fontWeight: FontWeight.w500,
    ),
    titleLarge: text.titleLarge?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w500,
    ),
    titleMedium: text.titleMedium?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: text.titleSmall?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: text.bodyLarge?.copyWith(fontSize: 15, height: 1.45),
    bodyMedium: text.bodyMedium?.copyWith(fontSize: 14, height: 1.4),
    bodySmall: text.bodySmall?.copyWith(
      fontSize: 13,
      color: AppColors.textSecondary,
      height: 1.4,
    ),
    labelLarge: text.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: text.labelMedium?.copyWith(
      fontSize: 12,
      color: AppColors.textMuted,
      fontWeight: FontWeight.w500,
    ),
  );
  const control = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.page,
    canvasColor: AppColors.page,
    textTheme: textTheme,
    splashFactory: InkSparkle.splashFactory,
    // Android: the system's fade-forward pages with predictive back; other
    // platforms keep their defaults (iOS slides).
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        ...const PageTransitionsTheme().builders,
        TargetPlatform.android: const PredictiveBackPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.page,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: const IconThemeData(color: AppColors.text, size: 22),
      actionsIconTheme: const IconThemeData(
        color: AppColors.textSecondary,
        size: 22,
      ),
    ),
    iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 20),
    dividerTheme: const DividerThemeData(
      color: AppColors.hairline,
      thickness: 1,
      space: 1,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: AppColors.hairline),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        disabledBackgroundColor: AppColors.raised,
        disabledForegroundColor: AppColors.textMuted,
        minimumSize: const Size.fromHeight(48),
        shape: control,
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        shape: control,
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        disabledForegroundColor: AppColors.textMuted.withValues(alpha: 0.4),
        shape: control,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.raised,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      floatingLabelStyle: const TextStyle(color: AppColors.accent),
      prefixIconColor: AppColors.textMuted,
      suffixIconColor: AppColors.textMuted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.page,
      selectedColor: AppColors.raisedHigh,
      side: const BorderSide(color: AppColors.hairline),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.textSecondary,
      ),
      secondaryLabelStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.text,
      ),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: AppColors.page,
        foregroundColor: AppColors.textSecondary,
        selectedBackgroundColor: AppColors.raisedHigh,
        selectedForegroundColor: AppColors.text,
        side: const BorderSide(color: AppColors.hairline),
        shape: control,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.textSecondary,
      subtitleTextStyle: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.raised,
      circularTrackColor: Colors.transparent,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.raised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.hairline),
      ),
      textStyle: textTheme.bodyMedium,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.hairline),
      ),
    ),
    bannerTheme: const MaterialBannerThemeData(
      backgroundColor: AppColors.card,
      dividerColor: AppColors.hairline,
    ),
    dropdownMenuTheme: const DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.raised),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.raisedHigh,
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: textTheme.bodySmall?.copyWith(color: AppColors.text),
      waitDuration: const Duration(milliseconds: 500),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.raisedHigh,
      contentTextStyle: textTheme.bodyMedium,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
