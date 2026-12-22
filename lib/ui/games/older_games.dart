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
import '../theme/app_theme.dart';
import '../widgets/skeleton.dart';
import 'game_list.dart';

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
      appBar: AppBar(title: const Text('Older games')),
      body: switch (state) {
        AsyncData(:final value) when value.isEmpty =>
          const Center(child: Text('No games yet.')),
        AsyncData(:final value) => _years(value),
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
        _ => const _MonthsSkeleton(),
      },
    );
  }

  /// A calendar per year, newest first; months without games are dimmed.
  Widget _years(List<ArchiveMonth> months) {
    final years = <int, Set<int>>{};
    for (final m in months) {
      years.putIfAbsent(m.year, () => {}).add(m.month);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final MapEntry(key: year, value: played) in years.entries) ...[
          Text('$year', style: displayStyle(28)),
          const SizedBox(height: 12),
          for (var row = 0; row < 3; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                spacing: 8,
                children: [
                  for (var m = row * 4 + 1; m <= row * 4 + 4; m++)
                    Expanded(
                      child: _MonthCell(
                        month: ArchiveMonth(year, m),
                        username: username,
                        played: played.contains(m),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}

/// Two years of the calendar while the months load.
class _MonthsSkeleton extends StatelessWidget {
  const _MonthsSkeleton();

  @override
  Widget build(BuildContext context) => Skeleton(
        label: 'Loading months',
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            for (var year = 0; year < 2; year++) ...[
              Bone.text(displayStyle(28), width: 72),
              const SizedBox(height: 12),
              for (var row = 0; row < 3; row++)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Row(
                    spacing: 8,
                    children: [
                      Expanded(child: Bone(height: 52, radius: 10)),
                      Expanded(child: Bone(height: 52, radius: 10)),
                      Expanded(child: Bone(height: 52, radius: 10)),
                      Expanded(child: Bone(height: 52, radius: 10)),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      );
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({
    required this.month,
    required this.username,
    required this.played,
  });

  final ArchiveMonth month;
  final String username;
  final bool played;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: played ? context.colors.control : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: context.colors.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: played
            ? () => context.push(
                '/games/$username/${month.year}/${month.month}',
              )
            : null,
        child: SizedBox(
          height: 52,
          child: Center(
            child: Text(
              _monthNames[month.month - 1].substring(0, 3),
              semanticsLabel:
                  '${monthName(month)}${played ? '' : ', no games'}',
              style: text.titleSmall?.copyWith(
                color: played
                    ? context.colors.text
                    : context.colors.textMuted.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
      ),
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
        AsyncError(:final error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                error is ChessComError
                    ? "chess.com couldn't send this month's games. "
                        'Try again later.'
                    : "Couldn't reach chess.com. Check your connection.",
                textAlign: TextAlign.center,
              ),
            ),
          ),
        // The filter works on games that are there, so it waits with them.
        _ => const Skeleton(
            label: 'Loading games',
            child: SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Bone(height: 56, radius: 10),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      spacing: 8,
                      children: [
                        Bone(width: 48, height: 40, radius: 10),
                        Bone(width: 64, height: 40, radius: 10),
                        Bone(width: 64, height: 40, radius: 10),
                      ],
                    ),
                  ),
                  GameListSkeleton(),
                ],
              ),
            ),
          ),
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
                prefixIcon: Icon(Icons.search_rounded),
                labelText: 'Opponent',
              ),
              onChanged: (v) => setState(() => _opponent = v),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          GameSliver(
            games: games,
            username: widget.username,
            analysed: analysed,
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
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
          setState(() => _result = [
                'Not found among ${widget.username}\'s standard chess games. '
                    'If it just finished, use "Analyse from PGN" in the menu.',
                if (p.skipped.isNotEmpty)
                  "chess.com couldn't send "
                      '${p.skipped.map(monthName).join(', ')}, '
                      'so it may be there.',
              ].join(' '));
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
          FilledButton(
            onPressed: _find,
            style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
            child: const Text('Find'),
          ),
      ],
    );
  }
}
