/// A player's recent standard-chess games, filterable by time class.
library;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show PieceKind;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../chesscom/chesscom_api.dart';
import '../../chesscom/models.dart';
import '../../data/repositories/archive_repository.dart';
import '../../providers.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import '../widgets/profile_avatar.dart';
import 'older_games.dart';

class GamesScreen extends ConsumerStatefulWidget {
  const GamesScreen({super.key, required this.username});

  final String username;

  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends ConsumerState<GamesScreen> {
  /// null = all time classes.
  TimeClass? _filter;

  /// Rows that have played their entrance (only the first screenful does).
  final _entered = <int>{};

  Future<void> _menu(_MenuItem item) async {
    switch (item) {
      case _MenuItem.months:
        await context.push('/games/${widget.username}/months');
      case _MenuItem.link:
        await _findByLink();
      case _MenuItem.settings:
        await context.push('/settings');
      case _MenuItem.about:
        await context.push('/about');
      case _MenuItem.engine:
        await context.push('/debug/engine');
      case _MenuItem.changeAccount:
        // Analyses and cached games stay; only the starting profile changes.
        await ref.read(settingsStoreProvider).setMyUsername(null);
        ref.invalidate(settingsProvider);
        if (mounted) context.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = recentGamesProvider(widget.username);
    final state = ref.watch(provider);
    final me = ref.watch(settingsProvider).value?.myUsername;
    final mine =
        me != null && me.toLowerCase() == widget.username.toLowerCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(mine ? 'Your profile' : 'Profile'),
        actions: [
          IconButton(
            tooltip: 'Search players',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push('/search'),
          ),
          PopupMenuButton<_MenuItem>(
            tooltip: 'Menu',
            icon: const Icon(Icons.more_vert_rounded),
            position: PopupMenuPosition.under,
            onSelected: _menu,
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _MenuItem.months,
                child: Text('Older games'),
              ),
              const PopupMenuItem(
                value: _MenuItem.link,
                child: Text('Find a game by link'),
              ),
              if (mine) ...[
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: _MenuItem.settings,
                  child: Text('Settings'),
                ),
                const PopupMenuItem(
                  value: _MenuItem.about,
                  child: Text('About'),
                ),
                const PopupMenuItem(
                  value: _MenuItem.engine,
                  child: Text('Engine test'),
                ),
                const PopupMenuItem(
                  value: _MenuItem.changeAccount,
                  child: Text('Change account'),
                ),
              ],
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(provider.future),
        child: switch (state) {
          AsyncData(:final value) => _list(value),
          AsyncError(:final error) => _message(
            error is UserNotFound
                ? 'No chess.com player is called "${widget.username}".'
                : "Couldn't reach chess.com. Check your connection and "
                      'pull down to try again.',
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Future<void> _findByLink() async {
    final game = await showFindGameDialog(context, widget.username);
    if (game != null && mounted) {
      await context.push('/review/${game.id}', extra: (game, widget.username));
    }
  }

  Widget _message(String text) => ListView(
    // A scrollable child keeps pull-to-refresh working on errors.
    children: [
      Padding(
        padding: const EdgeInsets.all(32),
        child: Text(text, textAlign: TextAlign.center),
      ),
    ],
  );

  Widget _list(RecentGames recent) {
    final analysed = ref.watch(completeAnalysesProvider).value ?? const {};
    final present = {for (final g in recent.games) g.timeClass};
    final games = _filter == null
        ? recent.games
        : recent.games.where((g) => g.timeClass == _filter).toList();

    return CustomScrollView(
      slivers: [
        if (recent.offline)
          SliverToBoxAdapter(
            child: MaterialBanner(
              content: const Text(
                "Offline: showing saved games. Pull down to refresh.",
              ),
              actions: [const SizedBox.shrink()],
            ),
          ),
        SliverToBoxAdapter(
          child: _PlayerHeader(username: widget.username, games: recent.games),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                _chip('All', null),
                for (final c in TimeClass.values)
                  if (present.contains(c)) _chip(timeClassName(c), c),
              ],
            ),
          ),
        ),
        if (games.isEmpty)
          SliverToBoxAdapter(
            // Plain text: a ListView here would get unbounded height.
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                recent.games.isEmpty
                    ? 'No finished standard chess games in the last month or two.'
                    : 'No games of this kind.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: games.length,
            itemBuilder: (context, i) => FadeRise(
              index: i,
              animate: i < 8 && _entered.add(i),
              child: GameTile(
                game: games[i],
                username: widget.username,
                analysed: analysed.contains(games[i].id),
              ),
            ),
          ),
      ],
    );
  }

  Widget _chip(String label, TimeClass? value) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (_) => setState(() {
        _filter = value;
        _entered.clear();
      }),
    ),
  );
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
    final (mark, colour, result) = switch (me.outcome) {
      Outcome.win => ('+', AppColors.positive, 'Won'),
      Outcome.loss => ('−', AppColors.negative, 'Lost'),
      Outcome.draw => ('=', AppColors.textMuted, 'Drawn'),
    };
    final details = [
      timeClassName(game.timeClass),
      formatTimeControl(game.timeControl),
      formatDate(game.endTime),
    ].join(' · ');

    return InkWell(
      onTap: () => context.push('/review/${game.id}', extra: (game, username)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: result,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colour.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ExcludeSemantics(
                  child: Text(
                    mark,
                    style: text.titleMedium?.copyWith(color: colour, height: 1),
                  ),
                ),
              ),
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
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      ProfileTitle(username: opp.username),
                      Flexible(
                        child: Text(
                          opp.username,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall,
                        ),
                      ),
                      ProfileFlag(username: opp.username),
                      const SizedBox(width: 8),
                      Text(
                        '${opp.rating}',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                          fontFeatures: tabular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(details, style: text.bodySmall),
                  if (game.openingName != null)
                    Text(
                      game.openingName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // The user's side, as a king from the board's piece set on
                // a light square, so both kings read on the dark page.
                Container(
                  width: 24,
                  height: 24,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppColors.evalLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Image(
                    image:
                        PieceSet.cburnettAssets[asWhite
                            ? PieceKind.whiteKing
                            : PieceKind.blackKing]!,
                    semanticLabel: asWhite ? 'Played White' : 'Played Black',
                  ),
                ),
                if (analysed) ...[
                  const SizedBox(height: 12),
                  const Icon(
                    Icons.insights_rounded,
                    size: 16,
                    color: AppColors.accent,
                    semanticLabel: 'Reviewed',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The searched player: picture, title, name, and their current rating in
/// each time control, read from their latest game of that kind.
enum _MenuItem { months, link, settings, about, engine, changeAccount }

class _PlayerHeader extends StatelessWidget {
  const _PlayerHeader({required this.username, required this.games});

  final String username;

  /// Newest first.
  final List<ChessComGame> games;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ratings = <TimeClass, int>{};
    String name = username;
    for (final g in games) {
      final me = g.playedWhite(username) ? g.white : g.black;
      ratings.putIfAbsent(g.timeClass, () => me.rating);
    }
    if (games.isNotEmpty) {
      // chess.com's capitalisation of the name.
      final g = games.first;
      name = (g.playedWhite(username) ? g.white : g.black).username;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          ProfileAvatar(username: username, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ProfileTitle(username: username),
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium,
                      ),
                    ),
                    ProfileFlag(username: username, size: 16),
                  ],
                ),
                if (ratings.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      for (final c in TimeClass.values)
                        if (ratings[c] case final r?)
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: '${timeClassName(c)} '),
                                TextSpan(
                                  text: '$r',
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            style: text.bodySmall?.copyWith(
                              fontFeatures: tabular,
                            ),
                          ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
