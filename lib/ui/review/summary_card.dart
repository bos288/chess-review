/// The game summary: opening, each player's accuracy and label counts.
library;

import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../analysis/game_review.dart';
import 'move_labels.dart';

/// Accuracy and label counts for both players, chess.com style.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.review,
    required this.whiteName,
    required this.blackName,
    required this.openingName,
  });

  final GameReview review;
  final String whiteName;
  final String blackName;
  final String? openingName;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final figures = text.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    String acc(double? a) => a == null ? '–' : a.toStringAsFixed(1);

    TableRow row(Widget label, String white, String black, {TextStyle? style}) =>
        TableRow(children: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: label),
          Text(white,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style ?? figures),
          Text(black,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style ?? figures),
        ]);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (openingName != null) ...[
              Text(openingName!, style: text.titleSmall),
              const SizedBox(height: 12),
            ],
            Table(
              columnWidths: const {
                0: FlexColumnWidth(),
                1: FixedColumnWidth(88),
                2: FixedColumnWidth(88),
              },
              children: [
                row(const SizedBox(), whiteName, blackName,
                    style: text.labelLarge),
                row(Text('Accuracy', style: text.titleMedium),
                    acc(review.white.accuracy), acc(review.black.accuracy),
                    style: text.titleMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )),
                for (final label in MoveLabel.values)
                  row(
                    Row(children: [
                      LabelBadge(label),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(label.title,
                            overflow: TextOverflow.ellipsis, maxLines: 1),
                      ),
                    ]),
                    '${review.white.count(label)}',
                    '${review.black.count(label)}',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LabelBadge extends StatelessWidget {
  const LabelBadge(this.label, {super.key, this.size = 20});

  final MoveLabel label;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: label.color, shape: BoxShape.circle),
        child: Text(
          label.symbol,
          style: TextStyle(
            color: const Color(0xFFFFFFFF),
            fontSize: size * 0.55,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
}
