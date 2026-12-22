/// A player's recent standard-chess games, filterable by time class.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../chesscom/chesscom_api.dart';
import '../../chesscom/models.dart';
import '../../data/repositories/archive_repository.dart';
import '../../providers.dart';
import '../widgets/profile_avatar.dart';
import 'game_list.dart';
import 'older_games.dart';
import 'rating_panel.dart';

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
        toolbarHeight: 72,
        title: Row(
          children: [
            ProfileAvatar(username: widget.username, size: 44),
            const SizedBox(width: 12),
            ProfileTitle(username: widget.username),
            Flexible(
              child: Text(
                _displayName(state.value?.games),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ProfileFlag(username: widget.username, size: 16),
          ],
        ),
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

  /// The name in chess.com's capitalisation, once a game shows it.
  String _displayName(List<ChessComGame>? games) {
    if (games == null || games.isEmpty) return widget.username;
    final g = games.first;
    return (g.playedWhite(widget.username) ? g.white : g.black).username;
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
          child: RatingPanel(
            username: widget.username,
            games: recent.games,
            selected: _filter,
            onSelect: (c) => setState(() {
              _filter = c;
              _entered.clear();
            }),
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
          GameSliver(
            games: games,
            username: widget.username,
            analysed: analysed,
            entered: _entered,
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }
}

enum _MenuItem { months, link, settings, about, engine, changeAccount }
