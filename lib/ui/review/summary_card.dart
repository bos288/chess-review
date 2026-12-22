/// The game summary: the two players with score and accuracy, the opening,
/// and the label counts.
library;

import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../analysis/game_review.dart';
import '../../chesscom/models.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import '../widgets/skeleton.dart';
import 'move_labels.dart';

export 'move_labels.dart' show LabelBadge;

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
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.review,
    required this.openingName,
  });

  /// Null while nothing is analysed yet: placeholders stand for the counts.
  final GameReview? review;
  final String? openingName;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    Widget count(MoveLabel label, int? n) => SizedBox(
      width: 56,
      child: n == null
          ? const Center(child: Bone(width: 20, height: 14))
          : Text(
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
        count(label, review?.white.count(label)),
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
        count(label, review?.black.count(label)),
      ],
    );

    final rows = Column(
      children: [
        for (final label in MoveLabel.values)
          SizedBox(height: _rowHeight, child: labelRow(label)),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (openingName case final name?) ...[
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(color: context.colors.textSecondary),
          ),
          const SizedBox(height: 12),
        ],
        if (review == null)
          Skeleton(label: 'Waiting for the analysis', child: rows)
        else
          rows,
      ],
    );
  }
}
