/// The game summary: the two players with score and accuracy, the opening,
/// and the label counts.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../analysis/game_review.dart';
import '../../chesscom/models.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import 'move_labels.dart';

export 'move_labels.dart' show LabelBadge;

/// The summary always lists labels in this order (MoveLabel's); these are
/// hidden until the arrow is opened.
const _moreLabels = {
  MoveLabel.excellent,
  MoveLabel.good,
  MoveLabel.book,
  MoveLabel.inaccuracy,
};

const _rowHeight = 36.0;

/// The two players side by side, White on the light half and Black on the
/// dark one: name, rating, score and accuracy.
class PlayersSlab extends StatelessWidget {
  const PlayersSlab({
    super.key,
    required this.white,
    required this.black,
    this.whiteProfile,
    this.blackProfile,
    this.whiteAccuracy,
    this.blackAccuracy,
  });

  final Player white;
  final Player black;
  final PlayerProfile? whiteProfile;
  final PlayerProfile? blackProfile;

  /// Null until enough of the game is analysed.
  final double? whiteAccuracy;
  final double? blackAccuracy;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: _Half(white, whiteProfile, whiteAccuracy, light: true)),
      const SizedBox(width: 2),
      Expanded(child: _Half(black, blackProfile, blackAccuracy, light: false)),
    ],
  );
}

class _Half extends StatelessWidget {
  const _Half(this.player, this.profile, this.accuracy, {required this.light});

  final Player player;
  final PlayerProfile? profile;
  final double? accuracy;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = light ? context.colors.onEvalLight : context.colors.onEvalDark;
    final quiet = light
        ? context.colors.onEvalLightMuted
        : context.colors.onEvalDarkMuted;
    final figure = displayStyle(36, color: ink);
    return Container(
      color: light ? context.colors.evalLight : context.colors.evalDark,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PlayerAvatar(
                name: player.username,
                // The other shade, so the initial shows on its own half.
                white: !light,
                size: 36,
                imageUrl: profile?.avatarUrl,
              ),
              const Spacer(),
              Text(
                formatScore(player.outcome),
                semanticsLabel: switch (player.outcome) {
                  Outcome.win => 'Won',
                  Outcome.loss => 'Lost',
                  Outcome.draw => 'Drew',
                },
                style: displayStyle(24, color: quiet),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (profile?.title case final title?) ...[
                TitleBadge(title),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  player.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(color: ink),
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
            '${player.rating}',
            style: text.bodySmall?.copyWith(
              color: quiet,
              fontFeatures: tabular,
            ),
          ),
          const SizedBox(height: 16),
          if (accuracy case final value?)
            // Counts up when it first appears.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 700),
              curve: appCurve,
              builder: (context, v, _) =>
                  Text(v.toStringAsFixed(1), style: figure),
            )
          else
            Text('–', style: figure),
          Text('Accuracy', style: text.bodySmall?.copyWith(color: quiet)),
        ],
      ),
    );
  }
}

/// The opening and how many moves of each kind the players made: White's
/// counts on the left and Black's on the right, under their halves.
class SummaryCard extends StatefulWidget {
  const SummaryCard({
    super.key,
    required this.review,
    required this.openingName,
  });

  final GameReview review;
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

    Widget count(MoveLabel label, int n) => SizedBox(
      width: 56,
      child: Text(
        '$n',
        textAlign: TextAlign.center,
        style: text.titleMedium?.copyWith(
          fontFeatures: tabular,
          fontWeight: FontWeight.w600,
          color: n == 0
              ? context.colors.textMuted
              : legibleOn(label.color, context.colors.page),
        ),
      ),
    );

    Widget labelRow(MoveLabel label) => Row(
      children: [
        count(label, review.white.count(label)),
        Expanded(
          child: Center(
            // One width for all, so badges and names line up.
            child: SizedBox(
              width: 120,
              child: Row(
                children: [
                  LabelBadge(label, size: 22),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      label.title,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        count(label, review.black.count(label)),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.openingName case final name?) ...[
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(color: context.colors.textSecondary),
          ),
          const SizedBox(height: 12),
        ],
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
