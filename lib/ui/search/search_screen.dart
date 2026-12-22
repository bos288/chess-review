/// Find another player. chess.com's public API has no name search, so the
/// suggestions are players already known here (looked at before, and the
/// user's opponents), plus an exact lookup of what was typed, which shows
/// whether that account exists.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../chesscom/chesscom_api.dart';
import '../../chesscom/models.dart';
import '../../providers.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import '../widgets/profile_avatar.dart';

/// Players the user has played recently, most recent first.
final _opponentsProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  final me = (await ref.watch(settingsProvider.future)).myUsername;
  if (me == null) return const [];
  try {
    final recent = await ref.watch(recentGamesProvider(me).future);
    final seen = <String>{};
    return [
      for (final g in recent.games)
        if (seen.add(
          (g.playedWhite(me) ? g.black : g.white).username.toLowerCase(),
        ))
          (g.playedWhite(me) ? g.black : g.white).username,
    ];
  } catch (_) {
    return const [];
  }
});

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

/// What the exact lookup of the typed name found.
sealed class _Lookup {
  const _Lookup();
}

class _Looking extends _Lookup {
  const _Looking();
}

class _Found extends _Lookup {
  const _Found(this.profile);
  final PlayerProfile profile;
}

class _Missing extends _Lookup {
  const _Missing();
}

/// chess.com couldn't be asked: the player may well exist.
class _Failed extends _Lookup {
  const _Failed();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _query = TextEditingController();
  Timer? _debounce;

  /// The typed name the lookup is for, and its result (null: none yet).
  String _looked = '';
  _Lookup? _lookup;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed(String text) {
    _debounce?.cancel();
    final name = text.trim();
    setState(() {
      _looked = name;
      _lookup = validUsername.hasMatch(name) ? const _Looking() : null;
    });
    if (_lookup == null) return;
    // One request once typing pauses, not one per letter.
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      _Lookup result;
      try {
        result = _Found(await ref.read(chessComApiProvider).profile(name));
      } on UserNotFound {
        result = const _Missing();
      } catch (_) {
        result = const _Failed();
      }
      if (mounted && _looked == name) setState(() => _lookup = result);
    });
  }

  Future<void> _open(String name) async {
    await ref.read(archiveRepositoryProvider).rememberUser(name);
    ref.invalidate(recentUsersProvider);
    if (mounted) unawaited(context.push(profilePath(name)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final q = _query.text.trim().toLowerCase();
    final recent = ref.watch(recentUsersProvider).value ?? const <String>[];
    final opponents = ref.watch(_opponentsProvider).value ?? const <String>[];

    // Known players matching what's typed: looked at before first, then
    // opponents; no duplicates, and the exact match is shown separately.
    final me = ref.watch(settingsProvider).value?.myUsername?.toLowerCase();
    final seen = <String>{q, ?me};
    List<String> matching(List<String> names) => [
      for (final n in names)
        if (n.toLowerCase().contains(q) && seen.add(n.toLowerCase())) n,
    ];
    final recentHits = matching(recent).take(8).toList();
    final opponentHits = matching(opponents).take(q.isEmpty ? 8 : 6).toList();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 0,
        title: TextField(
          controller: _query,
          autofocus: true,
          autocorrect: false,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'chess.com username',
            prefixIcon: const Icon(Icons.search_rounded),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            suffixIcon: _query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _query.clear();
                      _changed('');
                    },
                  ),
          ),
          onChanged: _changed,
          onSubmitted: (v) {
            if (validUsername.hasMatch(v.trim())) _open(v.trim());
          },
        ),
        actions: const [SizedBox(width: 16)],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (_lookup != null) ...[
            _section(text, 'Player'),
            switch (_lookup!) {
              _Looking() => ListTile(
                leading: PlayerAvatar(name: _looked, white: false, size: 40),
                title: Text(_looked),
                subtitle: const Text('Looking up…'),
              ),
              _Found(:final profile) => _PlayerRow(
                name: _looked,
                profile: profile,
                onTap: () => _open(_looked),
              ),
              _Missing() => ListTile(
                leading: const Icon(Icons.person_off_outlined),
                title: Text('No player called $_looked'),
              ),
              _Failed() => ListTile(
                leading: const Icon(Icons.cloud_off_rounded),
                title: Text("Couldn't look up $_looked"),
                subtitle: const Text('Tap to try again'),
                onTap: () => _changed(_looked),
              ),
            },
          ],
          if (recentHits.isNotEmpty) ...[
            _section(text, q.isEmpty ? 'Recent' : 'Looked at before'),
            for (final n in recentHits)
              _PlayerRow(
                name: n,
                onTap: () => _open(n),
                onRemove: () async {
                  await ref.read(archiveRepositoryProvider).forgetUser(n);
                  ref.invalidate(recentUsersProvider);
                },
              ),
          ],
          if (opponentHits.isNotEmpty) ...[
            _section(text, 'Your opponents'),
            for (final n in opponentHits)
              _PlayerRow(name: n, onTap: () => _open(n)),
          ],
          if (_lookup == null && recentHits.isEmpty && opponentHits.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                q.isEmpty
                    ? 'Type a chess.com username'
                    : 'Usernames are 3 to 25 letters, digits, _ or -',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _section(TextTheme text, String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
    child: Text(title, style: text.titleSmall),
  );
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    required this.name,
    required this.onTap,
    this.profile,
    this.onRemove,
  });

  final String name;
  final VoidCallback onTap;

  /// Already looked up; otherwise the row fetches it (cached).
  final PlayerProfile? profile;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    return ListTile(
      onTap: onTap,
      leading: p == null
          ? ProfileAvatar(username: name, size: 40)
          : PlayerAvatar(
              name: name,
              white: false,
              size: 40,
              imageUrl: p.avatarUrl,
            ),
      title: Row(
        children: [
          if (p == null)
            ProfileTitle(username: name)
          else if (p.title case final t?) ...[
            TitleBadge(t),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
          if (p == null)
            ProfileFlag(username: name)
          else if (p.country case final c?) ...[
            const SizedBox(width: 6),
            CountryFlag(c),
          ],
        ],
      ),
      trailing: onRemove == null
          ? const Icon(Icons.chevron_right_rounded)
          : IconButton(
              tooltip: 'Remove $name',
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: onRemove,
            ),
    );
  }
}
