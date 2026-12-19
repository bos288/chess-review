/// Finding older games: pick a month (with an opponent filter), or paste a
/// game link and search the player's archives for it.
library;

import 'dart:async';

import 'package:flutter/services.dart' show Clipboard;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../chesscom/chesscom_api.dart';
import '../../chesscom/game_link.dart';
import '../../chesscom/models.dart';
import '../../data/repositories/archive_repository.dart';
import '../../providers.dart';
import '../format.dart';
import 'games_screen.dart';

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];

String monthName(ArchiveMonth m) => '${_monthNames[m.month - 1]} ${m.year}';

/// Every month the player has games in, newest first.
class MonthsScreen extends ConsumerWidget {
  const MonthsScreen({super.key, required this.username});

  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(archiveMonthsProvider(username));
    return Scaffold(
      appBar: AppBar(title: Text('$username · months')),
      body: switch (state) {
        AsyncData(:final value) when value.isEmpty =>
          const Center(child: Text('No games yet.')),
        AsyncData(:final value) => ListView.builder(
            itemCount: value.length,
            itemBuilder: (context, i) => ListTile(
              leading: const Icon(Icons.calendar_month),
              title: Text(monthName(value[i])),
              onTap: () => context.push(
                  '/games/$username/${value[i].year}/${value[i].month}'),
            ),
          ),
        AsyncError(:final error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                error is UserNotFound
                    ? 'No chess.com player is called "$username".'
                    : "Couldn't reach chess.com. Check your connection.",
                textAlign: TextAlign.center,
              ),
            ),
          ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// One month's games, filtered by opponent and time class.
class MonthGamesScreen extends ConsumerStatefulWidget {
  const MonthGamesScreen({super.key, required this.username, required this.month});

  final String username;
  final ArchiveMonth month;

  @override
  ConsumerState<MonthGamesScreen> createState() => _MonthGamesScreenState();
}

class _MonthGamesScreenState extends ConsumerState<MonthGamesScreen> {
  String _opponent = '';
  TimeClass? _timeClass;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(monthGamesProvider((widget.username, widget.month)));
    final analysed = ref.watch(completeAnalysesProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(monthName(widget.month))),
      body: switch (state) {
        AsyncData(:final value) => _list(value, analysed),
        AsyncError() => const Center(
            child: Text("Couldn't reach chess.com. Check your connection."),
          ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _list(List<ChessComGame> all, Set<String> analysed) {
    final query = _opponent.trim().toLowerCase();
    final present = {for (final g in all) g.timeClass};
    final games = [
      for (final g in all)
        if ((_timeClass == null || g.timeClass == _timeClass) &&
            (query.isEmpty ||
                (g.playedWhite(widget.username) ? g.black : g.white)
                    .username
                    .toLowerCase()
                    .contains(query)))
          g,
    ];
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Opponent',
              ),
              onChanged: (v) => setState(() => _opponent = v),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(children: [
              _chip('All', null),
              for (final c in TimeClass.values)
                if (present.contains(c)) _chip(timeClassName(c), c),
            ]),
          ),
        ),
        if (games.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                all.isEmpty
                    ? 'No standard chess games this month.'
                    : 'No games match.',
                textAlign: TextAlign.center,
              ),
            ),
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
          selected: _timeClass == value,
          onSelected: (_) => setState(() => _timeClass = value),
        ),
      );
}

/// Asks for a chess.com game link and searches [username]'s archives for
/// it. Returns the game, or null if cancelled or not found.
Future<ChessComGame?> showFindGameDialog(BuildContext context, String username) =>
    showDialog<ChessComGame>(
      context: context,
      builder: (_) => _FindGameDialog(username: username),
    );

class _FindGameDialog extends ConsumerStatefulWidget {
  const _FindGameDialog({required this.username});

  final String username;

  @override
  ConsumerState<_FindGameDialog> createState() => _FindGameDialogState();
}

class _FindGameDialogState extends ConsumerState<_FindGameDialog> {
  final _link = TextEditingController();
  String? _error;
  GameSearch? _progress;
  StreamSubscription<GameSearch>? _sub;

  /// Set when the search ended without finding the game.
  String? _result;

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    _link.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) setState(() => _link.text = data!.text!.trim());
  }

  void _find() {
    final link = parseGameLink(_link.text);
    if (link == null) {
      setState(() => _error = "That isn't a chess.com game link.");
      return;
    }
    setState(() {
      _error = null;
      _progress = const GameSearch(checked: 0, total: 0);
    });
    _sub = ref
        .read(archiveRepositoryProvider)
        .findGame(widget.username, link)
        .listen(
      (p) {
        if (!mounted) return;
        if (p.found != null) {
          Navigator.of(context).pop(p.found);
        } else if (p.done) {
          setState(() => _result =
              'Not found among ${widget.username}\'s standard chess games.');
        } else {
          setState(() => _progress = p);
        }
      },
      onError: (Object e) {
        if (!mounted) return;
        setState(() => _result = e is UserNotFound
          ? 'No chess.com player is called "${widget.username}".'
            : "Couldn't reach chess.com. Check your connection.");
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _progress;
    final searching = p != null && _result == null;
    return AlertDialog(
      title: const Text('Find a game by link'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (p == null) ...[
            TextField(
              controller: _link,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'chess.com game link',
                errorText: _error,
                suffixIcon: IconButton(
                  tooltip: 'Paste',
                  icon: const Icon(Icons.content_paste),
                  onPressed: _paste,
                ),
              ),
              onSubmitted: (_) => _find(),
            ),
          ] else if (_result != null)
            Text(_result!)
          else ...[
            Text(p.month == null
                ? 'Looking up ${widget.username}\'s months…'
                : 'Checking ${monthName(p.month!)} '
                    '(${p.checked + 1} of ${p.total})'),
            const SizedBox(height: 12),
            LinearProgressIndicator(
                value: p.total == 0 ? null : p.checked / p.total),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_result != null ? 'Close' : 'Cancel'),
        ),
        if (!searching && _result == null)
          FilledButton(onPressed: _find, child: const Text('Find')),
      ],
    );
  }
}
