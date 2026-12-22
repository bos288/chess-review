/// User settings, kept in the database's key/value `settings` table.
library;

import '../engine/engine_config.dart';
import 'database.dart';

/// Storage limits offered in Settings, in MB.
const storageLimitChoices = [50, 200, 500, 1000];
const defaultStorageLimitMb = 200;

/// Which theme the app uses; [system] follows the phone.
enum AppThemeMode { system, light, dark }

class AppSettings {
  const AppSettings({
    this.storageLimitMb = defaultStorageLimitMb,
    this.threads,
    this.moveSounds = true,
    this.myUsername,
    this.themeMode = AppThemeMode.system,
    this.depth = EngineDepth.standard,
  });

  /// The app user's own chess.com account: the profile the app opens on.
  /// Null until the welcome screen has asked for it.
  final String? myUsername;

  final AppThemeMode themeMode;

  /// How long the engine looks at each position in new analyses.
  final EngineDepth depth;

  final int storageLimitMb;

  /// Sounds when stepping through a review.
  final bool moveSounds;

  /// Engine threads; null picks by the phone's core count.
  final int? threads;

  int get storageLimitBytes => storageLimitMb * 1024 * 1024;
}

class SettingsStore {
  SettingsStore(this._db);

  final AppDatabase _db;

  Future<AppSettings> load() async {
    final rows = {
      for (final r in await _db.select(_db.settings).get()) r.key: r.value,
    };
    return AppSettings(
      storageLimitMb:
          int.tryParse(rows['storageLimitMb'] ?? '') ?? defaultStorageLimitMb,
      threads: int.tryParse(rows['threads'] ?? ''),
      moveSounds: rows['moveSounds'] != 'false',
      myUsername: rows['myUsername'],
      themeMode:
          AppThemeMode.values.asNameMap()[rows['themeMode']] ??
          AppThemeMode.system,
      depth:
          EngineDepth.values.asNameMap()[rows['engineDepth']] ??
          EngineDepth.standard,
    );
  }

  Future<void> setMyUsername(String? name) => name == null
      ? (_db.delete(
          _db.settings,
        )..where((s) => s.key.equals('myUsername'))).go()
      : _put('myUsername', name);

  Future<void> setThemeMode(AppThemeMode mode) =>
      _put('themeMode', mode.name);

  Future<void> setDepth(EngineDepth depth) => _put('engineDepth', depth.name);

  /// The engine's measured nodes per second on this phone with [threads]
  /// threads, or null if it hasn't been measured.
  Future<int?> engineSpeed(int threads) async {
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals('engineSpeed$threads'))).getSingleOrNull();
    return int.tryParse(row?.value ?? '');
  }

  Future<void> setEngineSpeed(int threads, int nodesPerSecond) =>
      _put('engineSpeed$threads', '$nodesPerSecond');

  Future<void> setMoveSounds(bool on) => _put('moveSounds', '$on');

  Future<void> setStorageLimitMb(int mb) => _put('storageLimitMb', '$mb');

  Future<void> setThreads(int? threads) => threads == null
      ? (_db.delete(_db.settings)..where((s) => s.key.equals('threads'))).go()
      : _put('threads', '$threads');

  Future<void> _put(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
