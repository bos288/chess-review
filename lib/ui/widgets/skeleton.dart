/// Placeholders in the shape of a screen's content while it loads: the page
/// keeps its layout, and the real content takes the same places.
library;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Holds [Bone]s, which breathe together while this is on screen. It fades in
/// after a moment, so content that is ready at once shows no flash of it.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child, this.label = 'Loading'});

  final Widget child;

  /// Read by screen readers instead of the shapes.
  final String label;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: AppDurations.enter,
  )..forward();
  late final Animation<double> _shown = CurvedAnimation(
    parent: _enter,
    curve: const Interval(0.25, 1, curve: appCurve),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppDurations.breath,
  );
  late final Animation<double> _strength = Tween(
    begin: 1.0,
    end: 0.45,
  ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    child: ExcludeSemantics(
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _shown,
          child: _Pulse(strength: _strength, child: widget.child),
        ),
      ),
    ),
  );
}

class _Pulse extends InheritedWidget {
  const _Pulse({required this.strength, required super.child});

  final Animation<double> strength;

  @override
  bool updateShouldNotify(_Pulse old) => old.strength != strength;
}

/// A rounded block where something will appear.
class Bone extends StatelessWidget {
  const Bone({super.key, this.width, this.height = 12, this.radius = 4});

  /// The place of one line of text in [style], as tall as the text will be.
  static Widget text(TextStyle? style, {required double width}) => Builder(
    builder: (context) {
      final size = MediaQuery.textScalerOf(context)
          .scale(style?.fontSize ?? 14);
      return SizedBox(
        height: size * (style?.height ?? 1.2),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: Bone(width: width, height: size * 0.7),
        ),
      );
    },
  );

  /// Null fills the width.
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.raisedHigh,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    final pulse = context.dependOnInheritedWidgetOfExactType<_Pulse>();
    return pulse == null
        ? box
        : FadeTransition(opacity: pulse.strength, child: box);
  }
}
