/// App-wide Riverpod providers. Tests override [databaseProvider] and
/// [httpClientProvider] with in-memory and mock versions.
library;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'chesscom/chesscom_api.dart';
import 'chesscom/models.dart';
import 'data/database.dart';
import 'analysis/game_analyzer.dart';
import 'analysis/openings.dart';
import 'data/repositories/analysis_store.dart';
import 'data/repositories/archive_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/settings_store.dart';
import 'engine/engine_config.dart';
import 'engine/engine_factory.dart';
import 'engine/engine_speed.dart';
import 'ui/sound/move_sounds.dart';
import 'data/storage_manager.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final chessComApiProvider = Provider(
  (ref) => ChessComApi(ref.watch(httpClientProvider)),
);

final archiveRepositoryProvider = Provider(
  (ref) => ArchiveRepository(
    ref.watch(databaseProvider),
    ref.watch(chessComApiProvider),
    afterWrite: () => ref.read(storageManagerProvider).enforce(),
  ),
);

final recentUsersProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(archiveRepositoryProvider).recentUsers(),
);

final recentGamesProvider = FutureProvider.autoDispose
    .family<RecentGames, String>(
      (ref, username) =>
          ref.watch(archiveRepositoryProvider).recentGames(username),
      // Riverpod retries failed providers by default. Not here: an unknown user
      // stays unknown, ChessComApi already retries rate limits, and network
      // failures fall back to the cache. The user retries by pulling down.
      retry: (_, _) => null,
    );

final analysisStoreProvider = Provider(
  (ref) => AnalysisStore(ref.watch(databaseProvider)),
);

final gameAnalyzerProvider = Provider(
  (ref) => GameAnalyzer(
    ref.watch(analysisStoreProvider),
    settings: EngineSettings.forDepth(
      ref.watch(settingsProvider.select((s) => s.value?.depth)) ??
          EngineDepth.standard,
    ),
    afterComplete: () => ref.read(storageManagerProvider).enforce(),
  ),
);

/// Ids of games with a complete analysis (the "analysed" mark in lists).
final completeAnalysesProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(analysisStoreProvider).watchCompleteIds(),
);


/// Games analysed from a pasted PGN, with whose side each is seen from.
final pastedGamesProvider =
    StreamProvider.autoDispose<List<(ChessComGame, String)>>(
      (ref) => ref.watch(analysisStoreProvider).watchPasted(),
    );

final analysisRowProvider = StreamProvider.autoDispose
    .family<AnalysisRow?, String>(
      (ref, gameId) => ref.watch(analysisStoreProvider).watch(gameId),
    );

final positionEvalsProvider = StreamProvider.autoDispose
    .family<List<PositionEval>, String>(
      (ref, gameId) => ref.watch(analysisStoreProvider).watchPositions(gameId),
    );

/// Book positions and opening names, loaded once from the bundled asset.
final openingBookProvider = FutureProvider<OpeningBook>(
  (ref) async => OpeningBook.parse(
    await rootBundle.loadString('assets/openings/openings.tsv'),
  ),
);

/// The months a player has games in, newest first.
final archiveMonthsProvider = FutureProvider.autoDispose
    .family<List<ArchiveMonth>, String>(
      (ref, username) => ref.watch(archiveRepositoryProvider).months(username),
      retry: (_, _) => null,
    );

/// One month of a player's standard games, newest first.
final monthGamesProvider = FutureProvider.autoDispose
    .family<List<ChessComGame>, (String, ArchiveMonth)>(
      (ref, key) =>
          ref.watch(archiveRepositoryProvider).monthGames(key.$1, key.$2),
      retry: (_, _) => null,
    );

/// Plays move sounds; the review screen checks the setting first.
final moveSoundsProvider = Provider<MoveSounds>((ref) {
  final sounds = MoveSounds();
  ref.onDispose(sounds.dispose);
  return sounds;
});

final profileRepositoryProvider = Provider(
  (ref) => ProfileRepository(
    ref.watch(databaseProvider),
    ref.watch(chessComApiProvider),
  ),
);

/// A player's picture and title; null if unknown. Kept for the session.
final profileProvider = FutureProvider.family<PlayerProfile?, String>(
  (ref, username) =>
      ref.watch(profileRepositoryProvider).profile(username.toLowerCase()),
  retry: (_, _) => null,
);

final settingsStoreProvider = Provider(
  (ref) => SettingsStore(ref.watch(databaseProvider)),
);

/// Current settings; invalidate after changing them.
final settingsProvider = FutureProvider<AppSettings>(
  (ref) => ref.watch(settingsStoreProvider).load(),
);

/// Nodes per second on this phone with the chosen threads: from the last
/// analysis, or from a short test if there hasn't been one. Leaving Settings
/// stops the test. Null if it can't be told.
final engineSpeedProvider = FutureProvider.autoDispose<int?>((ref) async {
  final store = ref.watch(settingsStoreProvider);
  final chosen = (await ref.watch(
    settingsProvider.selectAsync((s) => (threads: s.threads)),
  )).threads;
  final threads = chosen ?? defaultThreads();
  final known = await store.engineSpeed(threads);
  if (known != null || !ref.mounted) return known;

  final engine = await startAnalysisEngine(threads: threads);
  if (!ref.mounted) {
    await engine.dispose();
    return null;
  }
  ref.onDispose(engine.dispose);
  try {
    final speed = await measureSpeed(engine);
    if (speed != null) await store.setEngineSpeed(threads, speed);
    return speed;
  } finally {
    await engine.dispose();
  }
}, retry: (_, _) => null);

final storageManagerProvider = Provider(
  (ref) => StorageManager(
    ref.watch(databaseProvider),
    () async =>
        (await ref.read(settingsStoreProvider).load()).storageLimitBytes,
  ),
);
