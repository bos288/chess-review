/// Start screen: enter a chess.com username, or pick a recent one.
library;

import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../providers.dart';
import '../review/move_labels.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import '../widgets/profile_avatar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _username = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  // chess.com usernames: letters, digits, '_' and '-', 3–25 characters.
  static final _valid = RegExp(r'^[A-Za-z0-9_-]{3,25}$');

  Future<void> _open(String name) async {
    final user = name.trim();
    if (!_valid.hasMatch(user)) return;
    await ref.read(archiveRepositoryProvider).rememberUser(user);
    ref.invalidate(recentUsersProvider);
    if (mounted) context.push('/games/${Uri.encodeComponent(user)}');
  }

  @override
  Widget build(BuildContext context) {
    final recent = ref.watch(recentUsersProvider).value ?? const [];
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chess Review'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Menu',
            icon: const Icon(Icons.more_vert_rounded),
            position: PopupMenuPosition.under,
            onSelected: (route) => context.push(route),
            itemBuilder: (_) => const [
              PopupMenuItem(value: '/settings', child: Text('Settings')),
              PopupMenuItem(value: '/about', child: Text('About')),
              PopupMenuItem(value: '/debug/engine', child: Text('Engine test')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const FadeRise(child: _HeroBoard()),
          const SizedBox(height: 24),
          FadeRise(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Review your chess.com games', style: text.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'Stockfish checks every move on this phone, marks the '
                  'mistakes and gives each player an accuracy.',
                  style: text.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FadeRise(
            index: 2,
            child: ValueListenableBuilder(
              valueListenable: _username,
              builder: (context, value, _) {
                final ok = _valid.hasMatch(value.text.trim());
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _username,
                      autocorrect: false,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        labelText: 'chess.com username',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      onSubmitted: _open,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: ok ? () => _open(value.text) : null,
                      child: const Text('Show games'),
                    ),
                  ],
                );
              },
            ),
          ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 32),
            Text('Recent players', style: text.labelMedium),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, name) in recent.indexed) ...[
                    if (i > 0) const Divider(indent: 56),
                    _RecentRow(
                      name: name,
                      onOpen: () => _open(name),
                      onRemove: () async {
                        await ref
                            .read(archiveRepositoryProvider)
                            .forgetUser(name);
                        ref.invalidate(recentUsersProvider);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({
    required this.name,
    required this.onOpen,
    required this.onRemove,
  });

  final String name;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onOpen,
    child: SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 16),
          ProfileAvatar(username: name, size: 32),
          const SizedBox(width: 12),
          ProfileTitle(username: name),
          Expanded(
            child: Text(name, style: Theme.of(context).textTheme.bodyLarge),
          ),
          IconButton(
            tooltip: 'Remove $name',
            icon: const Icon(Icons.close_rounded, size: 18),
            onPressed: onRemove,
          ),
          const SizedBox(width: 4),
        ],
      ),
    ),
  );
}

/// What a review looks like: Legall's mate after 5. Nxe5, a brilliant
/// queen sacrifice, with its badge on the board.
class _HeroBoard extends StatelessWidget {
  const _HeroBoard();

  static const _fen =
      'rn1qkbnr/ppp2p1p/3p2p1/4N3/2B1P1b1/2N5/PPPP1PPP/R1BQK2R b KQkq - 0 5';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) {
        final size = math.min(c.maxWidth, 280.0).floorToDouble();
        final sq = size / 8;
        final b = (sq * 0.6).clamp(18.0, 26.0);
        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: size,
                child: Stack(
                  children: [
                    StaticChessboard(
                      size: size,
                      orientation: Side.white,
                      fen: _fen,
                      lastMove: Move.parse('f3e5'),
                      settings: const StaticChessboardSettings(
                        colorScheme: slateBoard,
                        enableCoordinates: false,
                      ),
                    ),
                    // e5: file 4, rank 4 from White's side.
                    Positioned(
                      left: 5 * sq - b * 0.7,
                      top: 3 * sq - b * 0.3,
                      child: LabelBadge(MoveLabel.brilliant, size: b),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('5. Nxe5, Legall\'s queen sacrifice', style: text.labelMedium),
          ],
        );
      },
    );
  }
}
