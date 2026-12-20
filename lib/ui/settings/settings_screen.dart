/// Settings: storage limit and usage, clearing saved data, move sounds,
/// engine threads.
library;

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/settings_store.dart';
import '../../data/storage_manager.dart';
import '../../providers.dart';

final _usageProvider = FutureProvider.autoDispose<StorageUsage>(
  (ref) => ref.watch(storageManagerProvider).usage(),
);

String _mb(int bytes) => bytes < 1024 * 1024
    ? '${(bytes / 1024).ceil()} KB'
    : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    final usage = ref.watch(_usageProvider).value;
    final text = Theme.of(context).textTheme;

    Future<void> changed() async {
      ref.invalidate(settingsProvider);
      await ref.read(storageManagerProvider).enforce();
      ref.invalidate(_usageProvider);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                ListTile(title: Text('Storage', style: text.titleMedium)),
                ListTile(
                  title: const Text('Used'),
                  subtitle: Text(
                    usage == null
                        ? '…'
                        : '${_mb(usage.totalBytes)} of ${settings.storageLimitMb} MB '
                              '(games ${_mb(usage.archiveBytes)}, '
                              'analyses ${_mb(usage.analysisBytes)})',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (final mb in storageLimitChoices)
                        ButtonSegment(
                          value: mb,
                          label: Text(
                            mb >= 1000 ? '${mb ~/ 1000} GB' : '$mb MB',
                          ),
                        ),
                    ],
                    selected: {settings.storageLimitMb},
                    onSelectionChanged: (v) async {
                      await ref
                          .read(settingsStoreProvider)
                          .setStorageLimitMb(v.single);
                      await changed();
                    },
                  ),
                ),
                const ListTile(
                  dense: true,
                  subtitle: Text(
                    'Over the limit, the least recently used saved games are '
                    'removed first, then analyses. Starred games and '
                    'unfinished analyses are always kept.',
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: const Text('Clear saved game lists'),
                  subtitle: const Text(
                    'Analyses are kept; game lists are fetched again.',
                  ),
                  onTap: () async {
                    await ref.read(storageManagerProvider).clearArchives();
                    ref.invalidate(_usageProvider);
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Move sounds'),
                  subtitle: const Text('When stepping through a review'),
                  value: settings.moveSounds,
                  onChanged: (on) async {
                    await ref.read(settingsStoreProvider).setMoveSounds(on);
                    ref.invalidate(settingsProvider);
                  },
                ),
                const Divider(),
                ListTile(title: Text('Engine', style: text.titleMedium)),
                ListTile(
                  title: const Text('Threads'),
                  subtitle: Text(
                    'Auto uses up to 4 on phones with 8 or more cores. '
                    'This phone has ${Platform.numberOfProcessors} cores.',
                  ),
                  trailing: DropdownButton<int?>(
                    value: settings.threads,
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Auto')),
                      DropdownMenuItem(value: 1, child: Text('1')),
                      DropdownMenuItem(value: 2, child: Text('2')),
                      DropdownMenuItem(value: 4, child: Text('4')),
                    ],
                    onChanged: (v) async {
                      await ref.read(settingsStoreProvider).setThreads(v);
                      unawaited(changed());
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
