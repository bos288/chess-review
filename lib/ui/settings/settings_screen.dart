/// Settings: light or dark theme, storage limit and usage, clearing saved data, move sounds,
/// analysis depth, engine threads.
library;

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/settings_store.dart';
import '../../data/storage_manager.dart';
import '../../engine/engine_config.dart';
import '../../providers.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/section_card.dart';
import '../widgets/skeleton.dart';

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
          ? Skeleton(
              label: 'Loading settings',
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                children: [
                  for (final height in [80.0, 220.0, 72.0, 160.0]) ...[
                    Bone.text(displayStyle(16), width: 96),
                    const SizedBox(height: 8),
                    Bone(height: height, radius: 12),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              children: [
                SectionCard(
                  title: 'Appearance',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SegmentedButton<AppThemeMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: AppThemeMode.system,
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: AppThemeMode.light,
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: AppThemeMode.dark,
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (v) async {
                          await ref
                              .read(settingsStoreProvider)
                              .setThemeMode(v.single);
                          ref.invalidate(settingsProvider);
                        },
                      ),
                    ),
                  ],
                ),
                SectionCard(
                  title: 'Storage',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: _Usage(
                        usage: usage,
                        limitMb: settings.storageLimitMb,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Limit', style: text.titleSmall),
                          const SizedBox(height: 12),
                          SegmentedButton<int>(
                            showSelectedIcon: false,
                            segments: [
                              for (final mb in storageLimitChoices)
                                ButtonSegment(
                                  value: mb,
                                  label: Text(
                                    mb >= 1000 ? '${mb ~/ 1000} GB' : '$mb MB',
                                    maxLines: 1,
                                    softWrap: false,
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
                          const SizedBox(height: 12),
                          Text(
                            'Over the limit, the least recently used game '
                            'lists are removed first, then analyses. Starred '
                            'games and unfinished analyses are always kept.',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    ListTile(
                      title: const Text('Clear saved game lists'),
                      subtitle: const Text(
                        'Analyses are kept; game lists are fetched again',
                      ),
                      trailing: const Icon(Icons.delete_outline_rounded),
                      onTap: () async {
                        await ref.read(storageManagerProvider).clearArchives();
                        ref.invalidate(_usageProvider);
                      },
                    ),
                  ],
                ),
                SectionCard(
                  title: 'Review',
                  children: [
                    SwitchListTile(
                      title: const Text('Move sounds'),
                      subtitle: const Text('When stepping through a review'),
                      value: settings.moveSounds,
                      onChanged: (on) async {
                        await ref.read(settingsStoreProvider).setMoveSounds(on);
                        ref.invalidate(settingsProvider);
                      },
                    ),
                  ],
                ),
                SectionCard(
                  title: 'Engine',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: _Depth(
                        depth: settings.depth,
                        onChanged: (d) async {
                          await ref.read(settingsStoreProvider).setDepth(d);
                          ref.invalidate(settingsProvider);
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Threads', style: text.titleSmall),
                          const SizedBox(height: 12),
                          SegmentedButton<int?>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(value: null, label: Text('Auto')),
                              ButtonSegment(value: 1, label: Text('1')),
                              ButtonSegment(value: 2, label: Text('2')),
                              ButtonSegment(value: 4, label: Text('4')),
                            ],
                            selected: {settings.threads},
                            onSelectionChanged: (v) async {
                              await ref
                                  .read(settingsStoreProvider)
                                  .setThreads(v.single);
                              unawaited(changed());
                            },
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Auto uses up to 4 on phones with 8 or more '
                            'cores. This phone has '
                            '${Platform.numberOfProcessors}.',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    ListTile(
                      title: const Text('Engine test'),
                      subtitle: const Text('Check that Stockfish runs here'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/debug/engine'),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// The depth levels, each with the time it takes per move on this phone.
class _Depth extends ConsumerWidget {
  const _Depth({required this.depth, required this.onChanged});

  final EngineDepth depth;
  final ValueChanged<EngineDepth> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final speed = ref.watch(engineSpeedProvider);
    final nps = speed.isLoading ? null : speed.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Analysis depth', style: text.titleSmall),
        const SizedBox(height: 12),
        SegmentedButton<EngineDepth>(
          showSelectedIcon: false,
          segments: [
            for (final d in EngineDepth.values)
              ButtonSegment(
                value: d,
                label: Text(d.label, maxLines: 1, softWrap: false),
              ),
          ],
          selected: {depth},
          onSelectionChanged: (v) => onChanged(v.single),
        ),
        const SizedBox(height: 8),
        // One under each segment, which are equally wide.
        Row(
          children: [
            for (final d in EngineDepth.values)
              Expanded(
                child: Text(
                  nps == null ? '–' : formatSearchTime(d.nodes / nps),
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(
                    fontFeatures: tabular,
                    color: d == depth ? context.colors.text : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          speed.isLoading
              ? 'Measuring how fast this phone is…'
              : nps == null
              ? 'The time per move shows here after your next analysis.'
              : 'Estimated time per move on this phone. Some of your best '
                    'moves are checked twice. Deep also uses more battery.',
          style: text.bodySmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Games already analysed keep their depth until you re-analyse them.',
          style: text.bodySmall,
        ),
      ],
    );
  }
}

/// Space used against the limit: a bar with its two parts named below.
class _Usage extends StatelessWidget {
  const _Usage({required this.usage, required this.limitMb});

  /// Null while it is being measured.
  final StorageUsage? usage;
  final int limitMb;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final archives = usage?.archiveBytes ?? 0;
    final analyses = usage?.analysisBytes ?? 0;

    Widget part(Color colour, String name, int bytes) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: colour,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          usage == null ? name : '$name ${_mb(bytes)}',
          style: text.bodySmall?.copyWith(fontFeatures: tabular),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              usage == null ? '…' : _mb(usage!.totalBytes),
              style: displayStyle(24),
            ),
            const SizedBox(width: 8),
            Text('of $limitMb MB used', style: text.bodySmall),
          ],
        ),
        const SizedBox(height: 12),
        PartsBar(
          parts: [
            (archives, context.colors.textMuted),
            (analyses, context.colors.accent),
          ],
          total: limitMb * 1024 * 1024,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 20,
          runSpacing: 4,
          children: [
            part(context.colors.textMuted, 'Game lists', archives),
            part(context.colors.accent, 'Analyses', analyses),
          ],
        ),
      ],
    );
  }
}
