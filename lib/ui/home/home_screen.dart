/// Start screen: enter a chess.com username, or pick a recent one.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chess Review'),
        actions: [
          PopupMenuButton<String>(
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
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Review your finished chess.com games on this phone.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder(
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
                      border: OutlineInputBorder(),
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
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Recent', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final name in recent)
                  InputChip(
                    label: Text(name),
                    onPressed: () => _open(name),
                    onDeleted: () async {
                      await ref.read(archiveRepositoryProvider).forgetUser(name);
                      ref.invalidate(recentUsersProvider);
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
