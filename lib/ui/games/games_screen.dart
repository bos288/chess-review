/// A player's recent standard-chess games, filterable by time class.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../chesscom/chesscom_api.dart';
import '../../chesscom/models.dart';
import '../../data/repositories/archive_repository.dart';
import '../../providers.dart';
import '../format.dart';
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

  @override
  Widget build(BuildContext context) {
    final provider = recentGamesProvider(widget.username);
    final state = ref.watch(provider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.username),
        actions: [
          IconButton(
            tooltip: 'Older games',
            icon: const Icon(Icons.calendar_month),
            onPressed: () => context.push('/games/${widget.username}/months'),
          ),
          IconButton(
            tooltip: 'Find a game by link',
            icon: const Icon(Icons.link),
            onPressed: _findByLink,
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
                  "Offline: showing saved games. Pull down to refresh."),
              actions: [const SizedBox.shrink()],
            ),
          ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
            child: _message(recent.games.isEmpty
                ? 'No finished standard chess games in the last month or two.'
                : 'No games of this kind.'),
          )
        else
          SliverList.builder(
            itemCount: games.length,
            itemBuilder: (context, i) => GameTile(
              game: games[i],
              username: widget.username,
              analysed: analysed.contains(games[i].id),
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
          onSelected: (_) => setState(() => _filter = value),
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
    final asWhite = game.playedWhite(username);
    final me = asWhite ? game.white : game.black;
    final opp = asWhite ? game.black : game.white;
    final scheme = Theme.of(context).colorScheme;
    final (letter, colour) = switch (me.outcome) {
      Outcome.win => ('W', Colors.green.shade700),
      Outcome.loss => ('L', scheme.error),
      Outcome.draw => ('D', scheme.outline),
    };
    final details = [
      timeClassName(game.timeClass),
      formatTimeControl(game.timeControl),
      formatDate(game.endTime),
    ].join(' · ');

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colour,
        foregroundColor: Colors.white,
        child: Text(letter),
      ),
      title: Text('vs ${opp.username} (${opp.rating})'),
      subtitle: Text(
        [details, if (game.openingName != null) game.openingName!].join('\n'),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: game.openingName != null,
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.circle,
            size: 14,
            color: asWhite ? Colors.white : Colors.black87,
            semanticLabel: asWhite ? 'Played White' : 'Played Black',
            shadows: const [Shadow(blurRadius: 1)],
          ),
          if (analysed) ...[
            const SizedBox(height: 6),
            Icon(Icons.insights, size: 18, color: scheme.primary,
                semanticLabel: 'Analysed'),
          ],
        ],
      ),
      onTap: () => context.push('/review/${game.id}', extra: (game, username)),
    );
  }
}
