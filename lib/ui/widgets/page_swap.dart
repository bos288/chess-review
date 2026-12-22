/// Swaps two pages of one screen by pushing them sideways together, edge to
/// edge: the second lies to the right of the first. The screen is always
/// full, and two different layouts never show through each other.
library;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PageSwap extends StatelessWidget {
  const PageSwap({super.key, required this.second, required this.child});

  /// Whether [child] is the second page. Going back moves the other way.
  final bool second;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppDurations.enter,
      switchInCurve: pageCurve,
      // The old page runs backwards; flipped, it keeps pace with the new one.
      switchOutCurve: pageCurve.flipped,
      transitionBuilder: (child, a) => SlideTransition(
        position: Tween(
          begin: Offset(child.key == const ValueKey(true) ? 1 : -1, 0),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
      child: SizedBox.expand(
        key: ValueKey(second),
        child: RepaintBoundary(child: child),
      ),
    ),
  );
}
