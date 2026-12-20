/// The game summary: opening, each player's accuracy and label counts,
/// laid out like chess.com's Game Review in our own colours.
library;

import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../analysis/game_review.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import 'move_labels.dart';

export 'move_labels.dart' show LabelBadge;

const _column = 76.0;

/// Counted up front in the summary, as on chess.com ...
const _mainLabels = [
  MoveLabel.brilliant,
  MoveLabel.great,
  MoveLabel.best,
  MoveLabel.mistake,
  MoveLabel.miss,
  MoveLabel.blunder,
];

/// ... and behind the arrow.
const _moreLabels = [
  MoveLabel.excellent,
  MoveLabel.good,
  MoveLabel.book,
  MoveLabel.inaccuracy,
];

class SummaryCard extends StatefulWidget {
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
  State<SummaryCard> createState() => _SummaryCardState();
}

class _SummaryCardState extends State<SummaryCard> {
  bool _more = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final review = widget.review;
    final openingName = widget.openingName;

    Widget row(
      Widget label,
      Widget white,
      Widget black, {
      double height = 32,
    }) => SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(child: label),
          SizedBox(
            width: _column,
            child: Center(child: white),
          ),
          SizedBox(
            width: _column,
            child: Center(child: black),
          ),
        ],
      ),
    );

    Widget player(String name, bool white) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerAvatar(name: name, white: white, size: 32),
        const SizedBox(height: 4),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.bodySmall,
        ),
      ],
    );

    Widget count(MoveLabel label, int n) => Text(
      '$n',
      style: text.bodyMedium?.copyWith(
        fontFeatures: tabular,
        fontWeight: FontWeight.w500,
        color: n == 0 ? AppColors.textMuted : label.color,
      ),
    );

    Widget labelRow(MoveLabel label) => row(
      Row(
        children: [
          LabelBadge(label, size: 20),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              label.title,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
      count(label, review.white.count(label)),
      count(label, review.black.count(label)),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (openingName != null) ...[
              Row(
                children: [
                  const Icon(
                    Icons.menu_book_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      openingName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            row(
              const SizedBox(),
              player(widget.whiteName, true),
              player(widget.blackName, false),
              height: 56,
            ),
            const SizedBox(height: 8),
            row(
              Text('Accuracy', style: text.titleSmall),
              _AccuracyBox(value: review.white.accuracy, white: true),
              _AccuracyBox(value: review.black.accuracy, white: false),
              height: 48,
            ),
            const Padding(
              padding: EdgeInsets.only(top: 12, bottom: 4, right: 8),
              child: Divider(),
            ),
            for (final label in _mainLabels) labelRow(label),
            AnimatedSize(
              duration: AppDurations.swap,
              curve: appCurve,
              alignment: Alignment.topCenter,
              child: _more
                  ? Column(children: [for (final l in _moreLabels) labelRow(l)])
                  : const SizedBox(width: double.infinity),
            ),
            Center(
              child: IconButton(
                tooltip: _more ? 'Fewer move types' : 'All move types',
                onPressed: () => setState(() => _more = !_more),
                icon: AnimatedRotation(
                  turns: _more ? 0.5 : 0,
                  duration: AppDurations.swap,
                  curve: appCurve,
                  child: const Icon(Icons.keyboard_arrow_down_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A player's accuracy in a light (White) or dark (Black) box; the figure
/// counts up when it first appears.
class _AccuracyBox extends StatelessWidget {
  const _AccuracyBox({required this.value, required this.white});

  final double? value;
  final bool white;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      fontFeatures: tabular,
      fontWeight: FontWeight.w600,
      color: white ? AppColors.page : AppColors.text,
    );
    return Container(
      width: 64,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: white ? AppColors.evalLight : AppColors.evalDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.hairline),
      ),
      child: value == null
          ? Text('–', style: style)
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 700),
              curve: appCurve,
              builder: (context, v, _) =>
                  Text(v.toStringAsFixed(1), style: style),
            ),
    );
  }
}
