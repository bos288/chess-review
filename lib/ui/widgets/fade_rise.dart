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
  });

  final String name;
  final bool white;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: _box());

  Widget _box() => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: white ? AppColors.evalLight : AppColors.evalDark,
      borderRadius: BorderRadius.circular(size * 0.25),
      border: Border.all(color: AppColors.hairline),
    ),
    child: Text(
      name.isEmpty ? '?' : name.characters.first.toUpperCase(),
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: size * 0.46,
        fontWeight: FontWeight.w600,
        height: 1,
        color: white ? AppColors.page : AppColors.text,
      ),
    ),
  );
}
