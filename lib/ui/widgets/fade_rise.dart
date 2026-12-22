/// The one entrance: content fades in and rises a few pixels, staggered by
/// [index] for the first few items of a list.
library;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class FadeRise extends StatefulWidget {
  const FadeRise({
    super.key,
    required this.child,
    this.index = 0,
    this.animate = true,
  });

  final Widget child;

  /// Position in a list; delays the start (capped at six steps).
  final int index;

  /// False shows the child at once (e.g. a row scrolled back into view).
  final bool animate;

  @override
  State<FadeRise> createState() => _FadeRiseState();
}

class _FadeRiseState extends State<FadeRise>
    with SingleTickerProviderStateMixin {
  // The stagger is a delay at the start of one longer animation, so no
  // timers are involved.
  late final Duration _delay = AppDurations.stagger * widget.index.clamp(0, 6);
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppDurations.enter + _delay,
    value: widget.animate ? 0 : 1,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(
      _delay.inMicroseconds / _c.duration!.inMicroseconds,
      1,
      curve: appCurve,
    ),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) => Opacity(
      opacity: _t.value,
      child: Transform.translate(
        offset: Offset(0, 8 * (1 - _t.value)),
        child: child,
      ),
    ),
  );
}

/// A player's initial in a small rounded square, light for White and dark
/// for Black: tells the sides apart without looking like a checkbox.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.name,
    required this.white,
    this.size = 28,
    this.imageUrl,
  });

  final String name;
  final bool white;
  final double size;

  /// The player's chess.com picture; the initial shows until it loads, and
  /// instead of it if it can't.
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null) return ExcludeSemantics(child: _box(context));
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: (size * 3).round(),
          frameBuilder: (context, child, frame, sync) => frame == null
              ? _box(context)
              : sync
              ? child
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: AppDurations.swap,
                  curve: appCurve,
                  builder: (context, v, _) => Opacity(opacity: v, child: child),
                ),
          errorBuilder: (context, error, stack) => _box(context),
        ),
      ),
    );
  }

  Widget _box(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: white ? context.colors.evalLight : context.colors.evalDark,
      borderRadius: BorderRadius.circular(size * 0.25),
      border: Border.all(color: context.colors.hairline),
    ),
    child: Text(
      name.isEmpty ? '?' : name.characters.first.toUpperCase(),
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: size * 0.46,
        fontWeight: FontWeight.w600,
        height: 1,
        color: white ? context.colors.onEvalLight : context.colors.onEvalDark,
      ),
    ),
  );
}

/// A chess title (GM, IM, FM, ...) as a small tag beside a name.
class TitleBadge extends StatelessWidget {
  const TitleBadge(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    decoration: BoxDecoration(
      color: context.colors.accent,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      title,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        color: context.colors.onAccent,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
    ),
  );
}

/// A country as its flag. chess.com's own codes for the UK nations get their
/// flags; its other X- codes (international, regions) show nothing.
class CountryFlag extends StatelessWidget {
  const CountryFlag(this.code, {super.key, this.size = 14});

  final String code;
  final double size;

  static const _subdivisions = {
    'XE': 'gbeng', // England
    'XS': 'gbsct', // Scotland
    'XW': 'gbwls', // Wales
  };

  /// The flag emoji for [code], or null.
  static String? emoji(String code) {
    final c = code.toUpperCase();
    if (_subdivisions[c] case final tag?) {
      // Black flag + tag letters + cancel tag.
      return String.fromCharCodes([
        0x1F3F4,
        for (final u in tag.codeUnits) 0xE0000 + u,
        0xE007F,
      ]);
    }
    if (c.startsWith('X') || !RegExp(r'^[A-Z]{2}$').hasMatch(c)) return null;
    return String.fromCharCodes([
      for (final u in c.codeUnits) 0x1F1E6 + u - 0x41,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final e = emoji(code);
    if (e == null) return const SizedBox.shrink();
    return Semantics(
      label: 'Country $code',
      child: ExcludeSemantics(
        child: Text(
          e,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: size, height: 1.1),
        ),
      ),
    );
  }
}
