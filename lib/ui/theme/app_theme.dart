/// The app's look in its light and dark themes: cool slate surfaces, one
/// orange accent, a slate board, and one easing curve for all motion.
///
/// Our own palette and board (CLAUDE.md): never chess.com's colours.
library;

import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:material_ui/material_ui.dart';

/// The app's colours, one set per theme: `context.colors`. Surfaces and text
/// come from one cool slate ramp; the orange accent is used rarely.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.deepest,
    required this.page,
    required this.card,
    required this.raised,
    required this.raisedHigh,
    required this.hairline,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.positive,
    required this.negative,
    required this.evalLight,
    required this.onEvalLight,
    required this.onEvalLightMuted,
    required this.evalDark,
    required this.onEvalDark,
    required this.onEvalDarkMuted,
  });

  final Brightness brightness;

  /// Bars at the edge of the screen.
  final Color deepest;
  final Color page;
  final Color card;
  final Color raised;
  final Color raisedHigh;
  final Color hairline;
  final Color text;
  final Color textSecondary;
  final Color textMuted;

  /// Fills and marks: the primary action, selection, position marker.
  final Color accent;
  final Color onAccent;

  /// The accent as text, dark enough to read on light surfaces.
  final Color accentText;
  final Color positive;
  final Color negative;

  /// White's side of the eval bar, graph and summary, and its text.
  final Color evalLight;
  final Color onEvalLight;
  final Color onEvalLightMuted;

  /// Black's side, and its text.
  final Color evalDark;
  final Color onEvalDark;
  final Color onEvalDarkMuted;

  /// Inputs and cells to tap: raised on dark; white on light, where grey
  /// would look disabled.
  Color get control => brightness == Brightness.dark ? raised : card;

  static const dark = AppColors(
    brightness: Brightness.dark,
    deepest: Color(0xFF0C0E12),
    page: Color(0xFF111419),
    card: Color(0xFF191D24),
    raised: Color(0xFF232831),
    raisedHigh: Color(0xFF303743),
    hairline: Color(0x1AE6ECF5),
    text: Color(0xFFECEFF4),
    textSecondary: Color(0xFFA7AFBC),
    textMuted: Color(0xFF858E9C),
    accent: Color(0xFFFF7A1A),
    onAccent: Color(0xFF1A0E05),
    accentText: Color(0xFFFF8F3D),
    positive: Color(0xFF45C486),
    negative: Color(0xFFF0585C),
    evalLight: Color(0xFFEDEFF3),
    onEvalLight: Color(0xFF14181F),
    onEvalLightMuted: Color(0xFF566070),
    evalDark: Color(0xFF2A313C),
    onEvalDark: Color(0xFFECEFF4),
    onEvalDarkMuted: Color(0xFFA7AFBC),
  );

  static const light = AppColors(
    brightness: Brightness.light,
    deepest: Color(0xFFFFFFFF),
    page: Color(0xFFF3F4F7),
    card: Color(0xFFFFFFFF),
    raised: Color(0xFFE8EBF0),
    raisedHigh: Color(0xFFD9DEE6),
    hairline: Color(0x1F141A24),
    text: Color(0xFF14181F),
    textSecondary: Color(0xFF4E5766),
    textMuted: Color(0xFF626B7A),
    accent: Color(0xFFF9700E),
    onAccent: Color(0xFF1A0E05),
    accentText: Color(0xFFB54500),
    positive: Color(0xFF13794A),
    negative: Color(0xFFC62F33),
    evalLight: Color(0xFFFFFFFF),
    onEvalLight: Color(0xFF14181F),
    onEvalLightMuted: Color(0xFF566070),
    evalDark: Color(0xFF2A313C),
    onEvalDark: Color(0xFFECEFF4),
    onEvalDarkMuted: Color(0xFFA7AFBC),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      deepest: mix(deepest, other.deepest),
      page: mix(page, other.page),
      card: mix(card, other.card),
      raised: mix(raised, other.raised),
      raisedHigh: mix(raisedHigh, other.raisedHigh),
      hairline: mix(hairline, other.hairline),
      text: mix(text, other.text),
      textSecondary: mix(textSecondary, other.textSecondary),
      textMuted: mix(textMuted, other.textMuted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentText: mix(accentText, other.accentText),
      positive: mix(positive, other.positive),
      negative: mix(negative, other.negative),
      evalLight: mix(evalLight, other.evalLight),
      onEvalLight: mix(onEvalLight, other.onEvalLight),
      onEvalLightMuted: mix(onEvalLightMuted, other.onEvalLightMuted),
      evalDark: mix(evalDark, other.evalDark),
      onEvalDark: mix(onEvalDark, other.onEvalDark),
      onEvalDarkMuted: mix(onEvalDarkMuted, other.onEvalDarkMuted),
    );
  }
}

extension AppColorsOf on BuildContext {
  /// The current theme's colours.
  AppColors get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.light
            ? AppColors.light
            : AppColors.dark);
  }
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// [colour] as text on [background]: moved towards black or white just far
/// enough to read (4.5 to 1).
Color legibleOn(Color colour, Color background) {
  final end = background.computeLuminance() > 0.4
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  var c = colour;
  for (var t = 0.05; t < 1 && _contrast(c, background) < 4.5; t += 0.05) {
    c = Color.lerp(colour, end, t)!;
  }
  return c;
}

/// The easing curve for everything but whole pages, cubic-bezier(0.22, 1, 0.36, 1).
const appCurve = Curves.easeOutQuint;

/// For a whole page crossing the screen: [appCurve] would jump half the way
/// in the first few frames.
const pageCurve = Curves.easeInOutCubic;

abstract final class AppDurations {
  static const press = Duration(milliseconds: 150);
  static const swap = Duration(milliseconds: 220);
  static const enter = Duration(milliseconds: 400);
  static const stagger = Duration(milliseconds: 45);

  /// One dimming of loading placeholders.
  static const breath = Duration(milliseconds: 900);
}

const _slateLight = Color(0xFFDDE3EA);
const _slateDark = Color(0xFF8293A8);

/// Our board, the same in both themes: cool slate squares, an orange
/// last-move tint.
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
  lastMove: HighlightDetails(solidColor: Color(0x80FF7A1A)),
  selected: HighlightDetails(solidColor: Color(0x66FF7A1A)),
  validMoves: Color(0x40111419),
  validPremoves: Color(0x40111419),
);

/// Tabular figures, for every number that sits in a column or changes.
const tabular = [FontFeature.tabularFigures()];

/// The app's one typeface: a sturdy grotesque, a little wide in headings and
/// scores (as on a tournament board), at its normal width everywhere else.
const appFont = 'Archivo';

/// Names, headings and big figures: semibold and wider than running text.
/// Without a [color], the surrounding text's.
TextStyle displayStyle(double size, {Color? color}) => TextStyle(
  fontFamily: appFont,
  fontSize: size,
  height: 1.1,
  color: color,
  fontWeight: FontWeight.w600,
  fontVariations: const [
    FontVariation('wght', 600),
    FontVariation('wdth', 112),
  ],
  fontFeatures: tabular,
);

ThemeData buildAppTheme([AppColors c = AppColors.dark]) {
  final dark = c.brightness == Brightness.dark;
  final scheme = (dark ? const ColorScheme.dark() : const ColorScheme.light())
      .copyWith(
        primary: c.accent,
        onPrimary: c.onAccent,
        secondary: c.accent,
        onSecondary: c.onAccent,
        primaryContainer: c.raisedHigh,
        onPrimaryContainer: c.text,
        secondaryContainer: c.raisedHigh,
        onSecondaryContainer: c.text,
        surface: c.page,
        onSurface: c.text,
        onSurfaceVariant: c.textSecondary,
        surfaceContainerLowest: c.deepest,
        surfaceContainerLow: c.card,
        surfaceContainer: c.card,
        surfaceContainerHigh: c.raised,
        surfaceContainerHighest: c.raisedHigh,
        outline: c.textMuted,
        outlineVariant: c.hairline,
        error: c.negative,
        onError: c.page,
      );

  final base = ThemeData(
    brightness: c.brightness,
    colorScheme: scheme,
    fontFamily: appFont,
  );
  final text = base.textTheme.apply(bodyColor: c.text, displayColor: c.text);
  final textTheme = text.copyWith(
    headlineSmall: displayStyle(28, color: c.text),
    titleLarge: displayStyle(20, color: c.text),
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
      color: c.textSecondary,
      height: 1.4,
    ),
    labelLarge: text.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: text.labelMedium?.copyWith(
      fontSize: 12,
      color: c.textMuted,
      fontWeight: FontWeight.w500,
    ),
  );
  const control = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  );

  return base.copyWith(
    extensions: [c],
    scaffoldBackgroundColor: c.page,
    canvasColor: c.page,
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
      backgroundColor: c.page,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: IconThemeData(color: c.text, size: 22),
      actionsIconTheme: IconThemeData(color: c.textSecondary, size: 22),
    ),
    iconTheme: IconThemeData(color: c.textSecondary, size: 20),
    dividerTheme: DividerThemeData(color: c.hairline, thickness: 1, space: 1),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: c.hairline),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        disabledBackgroundColor: c.raised,
        disabledForegroundColor: c.textMuted,
        minimumSize: const Size.fromHeight(48),
        shape: control,
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accentText,
        shape: control,
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: c.textSecondary,
        disabledForegroundColor: c.textMuted.withValues(alpha: 0.4),
        shape: control,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.control,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: TextStyle(color: c.textSecondary),
      floatingLabelStyle: TextStyle(color: c.accentText),
      prefixIconColor: c.textMuted,
      suffixIconColor: c.textMuted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.accent, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.page,
      selectedColor: c.raisedHigh,
      side: BorderSide(color: c.hairline),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(color: c.textSecondary),
      secondaryLabelStyle: textTheme.bodyMedium?.copyWith(color: c.text),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: c.page,
        foregroundColor: c.textSecondary,
        selectedBackgroundColor: c.raisedHigh,
        selectedForegroundColor: c.text,
        side: BorderSide(color: c.hairline),
        shape: control,
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.textSecondary,
      titleTextStyle: textTheme.bodyLarge,
      subtitleTextStyle: textTheme.bodySmall,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.raised,
      circularTrackColor: Colors.transparent,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.raised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.hairline),
      ),
      textStyle: textTheme.bodyMedium,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.hairline),
      ),
    ),
    bannerTheme: MaterialBannerThemeData(
      backgroundColor: c.card,
      dividerColor: c.hairline,
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(backgroundColor: WidgetStatePropertyAll(c.raised)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.raisedHigh,
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: textTheme.bodySmall?.copyWith(color: c.text),
      waitDuration: const Duration(milliseconds: 500),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.raisedHigh,
      contentTextStyle: textTheme.bodyMedium,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
