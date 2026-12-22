/// Games as a list grouped by day, each with its final position on a small
/// board and the player's score as in a tournament table (1, 0, ½).
library;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../chesscom/models.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/skeleton.dart';

/// A sliver of [games] (newest first) under day headings.
class GameSliver extends StatelessWidget {
  const GameSliver({
    super.key,
    required this.games,
    required this.username,
    required this.analysed,
    this.entered,
  });

  final List<ChessComGame> games;
  final String username;

  /// Ids of games with a complete analysis.
  final Set<String> analysed;

  /// Rows that have played their entrance (only the first screenful does);
  /// null for no entrance.
  final Set<int>? entered;

  @override
  Widget build(BuildContext context) {
    // Rows: a day heading with its games, then each of them.
    final rows = <Object>[];
    List<ChessComGame>? day;
    String? label;
    for (final g in games) {
      final l = formatDay(g.endTime);
      if (l != label) {
        label = l;
        rows.add((l, day = <ChessComGame>[]));
      }
      day!.add(g);
      rows.add(g);
    }
    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (context, i) => FadeRise(
        index: i,
        animate: i < 8 && (entered?.add(i) ?? false),
        child: switch (rows[i]) {
          final ChessComGame g => GameTile(
            game: g,
            username: username,
            analysed: analysed.contains(g.id),
          ),
          (final String label, final List<ChessComGame> day) => _DayHeading(
            label: label,
            results: [
              for (final g in day)
                (g.playedWhite(username) ? g.white : g.black).outcome,
            ],
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}

/// The day, and the points scored that day out of the games played.
class _DayHeading extends StatelessWidget {
  const _DayHeading({required this.label, required this.results});

  final String label;
  final List<Outcome> results;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.titleSmall)),
          Text(
            '${formatPoints(results)} / ${results.length}',
            semanticsLabel:
                '${formatPoints(results)} points from ${results.length}',
            style: text.bodySmall?.copyWith(fontFeatures: tabular),
          ),
        ],
      ),
    );
  }
}

/// A day of [GameSliver] while the games load: a heading, then empty boards
/// with lines of text beside them.
class GameListSkeleton extends StatelessWidget {
  const GameListSkeleton({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Bone.text(text.titleSmall, width: 72),
              Bone.text(text.bodySmall, width: 32),
            ],
          ),
        ),
        for (var i = 0; i < rows; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Bone(
                  width: _FinalPosition._size,
                  height: _FinalPosition._size,
                  radius: 6,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Uneven, like names and openings.
                      Bone.text(text.titleMedium, width: 120.0 + i % 3 * 18),
                      const SizedBox(height: 4),
                      Bone.text(text.bodySmall, width: 170.0 - i % 2 * 30),
                      Bone.text(text.bodySmall, width: 110.0 + i % 3 * 12),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const SizedBox(
                  width: 28,
                  child: Center(child: Bone(width: 16, height: 22)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class GameTile extends StatelessWidget {
  const GameTile({
    super.key,
    required this.game,
    required this.username,
    this.analysed = false,
  });

  final ChessComGame game;
  final String username;
  final bool analysed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final asWhite = game.playedWhite(username);
    final me = asWhite ? game.white : game.black;
    final opp = asWhite ? game.black : game.white;
    final (colour, result) = switch (me.outcome) {
      Outcome.win => (context.colors.positive, 'Won'),
      Outcome.loss => (context.colors.negative, 'Lost'),
      Outcome.draw => (context.colors.textSecondary, 'Drawn'),
    };
    final details = [
      asWhite ? 'White' : 'Black',
      if (game.timeControl.isNotEmpty) formatTimeControl(game.timeControl),
      ?endReason(game),
    ].join(' · ');

    return InkWell(
      onTap: () => context.push('/review/${game.id}', extra: (game, username)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            _FinalPosition(
              fen: game.finalFen,
              asWhite: asWhite,
              reviewed: analysed,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ProfileAvatar(
                        username: opp.username,
                        white: !asWhite,
                        size: 20,
                        lookUp: game.chessComPlayers,
                      ),
                      const SizedBox(width: 8),
                      if (game.chessComPlayers)
                        ProfileTitle(username: opp.username),
                      Flexible(
                        child: Text(
                          opp.username,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium,
                        ),
                      ),
                      if (game.chessComPlayers)
                        ProfileFlag(username: opp.username),
                      if (opp.rating > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${opp.rating}',
                          style: text.bodySmall?.copyWith(
                            fontFeatures: tabular,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (game.openingName case final opening?)
                    Text(
                      opening,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 28,
              child: Text(
                formatScore(me.outcome),
                semanticsLabel: result,
                textAlign: TextAlign.center,
                style: displayStyle(24, color: colour),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The game's last position from the player's side, with an ember tick once
/// the game is reviewed.
class _FinalPosition extends StatelessWidget {
  const _FinalPosition({
    required this.fen,
    required this.asWhite,
    required this.reviewed,
  });

  static const _size = 72.0;

  final String? fen;
  final bool asWhite;
  final bool reviewed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        ExcludeSemantics(
          child: RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: StaticChessboard(
                size: _size,
                orientation: asWhite ? Side.white : Side.black,
                fen: fen ?? '8/8/8/8/8/8/8/8 w - - 0 1',
                settings: const StaticChessboardSettings(
                  colorScheme: slateBoard,
                  enableCoordinates: false,
                ),
              ),
            ),
          ),
        ),
        if (reviewed)
          Positioned(
            right: -5,
            bottom: -5,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: context.colors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.page, width: 2),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 12,
                color: context.colors.onAccent,
                semanticLabel: 'Reviewed',
              ),
            ),
          ),
      ],
    ),
  );
}
