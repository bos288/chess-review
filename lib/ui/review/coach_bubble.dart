/// The coach above the board: our own avatar (a knight from the board's
/// piece set on an ember tile, never chess.com's coach) with a speech bubble
/// naming the move's label, and for notable moves saying why.
library;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show PieceKind;
import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../theme/app_theme.dart';
import 'move_labels.dart';

/// Fixed, so the board below never moves as the text changes.
const coachHeight = 96.0;

class CoachBubble extends StatelessWidget {
  const CoachBubble({
    super.key,
    required this.moveName,
    required this.label,
    required this.reason,
  });

  /// "12... Nf6", or null before the first move.
  final String? moveName;

  /// Null while the move is still being analysed.
  final MoveLabel? label;
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = this.label;
    final Widget headline;
    if (moveName == null) {
      headline = Text('Let\'s go through the game', style: text.titleSmall);
    } else if (label == null) {
      headline = Text(
        '$moveName is being analysed',
        style: text.titleSmall?.copyWith(color: context.colors.textSecondary),
      );
    } else {
      headline = Row(
        children: [
          LabelBadge(label, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$moveName '),
                  TextSpan(
                    text: label.phrase,
                    style: TextStyle(
                      color: legibleOn(label.color, context.colors.raised),
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleSmall,
            ),
          ),
        ],
      );
    }

    return SizedBox(
      height: coachHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _CoachAvatar(),
            const SizedBox(width: 4),
            Expanded(
              child: CustomPaint(
                painter: _BubblePainter(context.colors),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
                  child: AnimatedSwitcher(
                    duration: AppDurations.swap,
                    switchInCurve: appCurve,
                    switchOutCurve: appCurve,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topLeft,
                      children: [...previous, ?current],
                    ),
                    child: Column(
                      key: ValueKey('$moveName$label$reason'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        headline,
                        if (reason != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            reason!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(
                              color: context.colors.textSecondary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoachAvatar extends StatelessWidget {
  const _CoachAvatar();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.accent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Image(image: PieceSet.cburnettAssets[PieceKind.whiteKnight]!),
    ),
  );
}

/// A raised rounded box with a small tail pointing at the avatar.
class _BubblePainter extends CustomPainter {
  const _BubblePainter(this.colors);

  final AppColors colors;

  static const _tail = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(_tail, 0, size.width - _tail, size.height),
      const Radius.circular(12),
    );
    final path = Path()
      ..addRRect(body)
      ..moveTo(_tail, 14)
      ..lineTo(0, 22)
      ..lineTo(_tail, 30)
      ..close();
    canvas.drawPath(path, Paint()..color = colors.raised);
    canvas.drawRRect(
      body,
      Paint()
        ..color = colors.hairline
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.colors != colors;
}
