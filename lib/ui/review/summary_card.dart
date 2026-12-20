/// The game summary: opening, each player's accuracy and label counts,
/// laid out like chess.com's Game Review in our own colours.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../analysis/game_review.dart';
import '../../chesscom/models.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import 'move_labels.dart';

export 'move_labels.dart' show LabelBadge;

const _column = 76.0;

/// The summary always lists labels in this order (MoveLabel's); these are
/// hidden until the arrow is opened.
const _moreLabels = {
  MoveLabel.excellent,
  MoveLabel.good,
  MoveLabel.book,
  MoveLabel.inaccuracy,
};

const _rowHeight = 32.0;

class SummaryCard extends StatefulWidget {
  const SummaryCard({
    super.key,
    required this.review,
    required this.white,
    required this.black,
    this.whiteProfile,
    this.blackProfile,
    required this.openingName,
  });

  final GameReview review;
  final Player white;
  final Player black;
  final PlayerProfile? whiteProfile;
  final PlayerProfile? blackProfile;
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

    Widget player(Player p, PlayerProfile? profile, bool white) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerAvatar(
          name: p.username,
          white: white,
          size: 36,
          imageUrl: profile?.avatarUrl,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (profile?.title case final title?) ...[
              TitleBadge(title),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                p.username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
            ),
            if (profile?.country case final c?
                when CountryFlag.emoji(c) != null) ...[
              const SizedBox(width: 4),
              CountryFlag(c, size: 12),
            ],
          ],
        ),
        Text(
          '${p.rating}',
          style: text.labelSmall?.copyWith(
            color: AppColors.textMuted,
            fontFeatures: tabular,
          ),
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
              player(widget.white, widget.whiteProfile, true),
              player(widget.black, widget.blackProfile, false),
              height: 76,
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
            _LabelRows(more: _more, rowHeight: _rowHeight, builder: labelRow),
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

/// The label rows. Opening the arrow slides the hidden rows into their
/// places in the order and moves the others down to make room; closing
/// reverses it.
class _LabelRows extends StatelessWidget {
  const _LabelRows({
    required this.more,
    required this.rowHeight,
    required this.builder,
  });

  final bool more;
  final double rowHeight;
  final Widget Function(MoveLabel) builder;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final l in MoveLabel.values)
        if (more || !_moreLabels.contains(l)) l,
    ];
    double top(MoveLabel l) {
      if (shown.contains(l)) return shown.indexOf(l) * rowHeight;
      // Hidden: tucked under the row it will appear after.
      final before = shown.where((s) => s.index < l.index).length;
      return math.max(0, before - 1) * rowHeight;
    }

    return AnimatedContainer(
      duration: AppDurations.swap,
      curve: appCurve,
      height: shown.length * rowHeight,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(),
      child: Stack(
        children: [
          // Hidden rows first, so they slide out from under the others.
          for (final l in [
            ...MoveLabel.values.where(_moreLabels.contains),
            ...MoveLabel.values.where((l) => !_moreLabels.contains(l)),
          ])
            AnimatedPositioned(
              key: ValueKey(l),
              duration: AppDurations.swap,
              curve: appCurve,
              top: top(l),
              left: 0,
              right: 0,
              height: rowHeight,
              child: AnimatedOpacity(
                duration: AppDurations.swap,
                curve: appCurve,
                opacity: shown.contains(l) ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !shown.contains(l),
                  child: ExcludeSemantics(
                    excluding: !shown.contains(l),
                    child: builder(l),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
