/// The vertical evaluation bar beside the board: White's share fills from
/// White's side, and the score sits at the end of the side that is better.
library;

import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../theme/app_theme.dart';

const evalLight = AppColors.evalLight;
const evalDark = AppColors.evalDark;

class EvalBar extends StatelessWidget {
  const EvalBar({
    super.key,
    required this.whiteWin,
    required this.text,
    required this.whiteAtBottom,
    required this.height,
    this.width = 20,
  });

  /// White's expected points, 0..1.
  final double whiteWin;
  final String text;
  final bool whiteAtBottom;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Evaluation $text',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: whiteWin.clamp(0.0, 1.0)),
        duration: AppDurations.enter,
        curve: appCurve,
        builder: (context, w, _) {
          final whiteBetter = w >= 0.5;
          final textAtBottom = whiteBetter == whiteAtBottom;
          return SizedBox(
            width: width,
            height: height,
            child: Stack(
              children: [
                const Positioned.fill(child: ColoredBox(color: evalDark)),
                Positioned(
                  left: 0,
                  right: 0,
                  top: whiteAtBottom ? null : 0,
                  bottom: whiteAtBottom ? 0 : null,
                  height: height * w,
                  child: const ColoredBox(color: evalLight),
                ),
                Positioned(
                  left: 1,
                  right: 1,
                  top: textAtBottom ? null : 3,
                  bottom: textAtBottom ? 3 : null,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        fontFeatures: tabular,
                        color: whiteBetter ? evalDark : evalLight,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Short unsigned score for the bar: "1.3", "M3", "1-0", "½".
String evalBarText(PositionEval? e, {required bool whiteToMove}) {
  if (e == null) return '';
  switch (e.terminal) {
    case 'checkmate':
      return whiteToMove ? '0-1' : '1-0';
    case 'stalemate':
      return '½';
  }
  if (e.mate != null) return 'M${e.mate!.abs()}';
  return ((e.cp ?? 0).abs() / 100).toStringAsFixed(1);
}
