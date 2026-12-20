/// User settings, kept in the database's key/value `settings` table.
library;

import 'database.dart';

/// Storage limits offered in Settings, in MB.
const storageLimitChoices = [50, 200, 500, 1000];
const defaultStorageLimitMb = 200;

class AppSettings {
  const AppSettings({
    this.storageLimitMb = defaultStorageLimitMb,
    this.threads,
    this.moveSounds = true,
  });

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
    );
  }

  Future<void> setMoveSounds(bool on) => _put('moveSounds', '$on');

  Future<void> setStorageLimitMb(int mb) => _put('storageLimitMb', '$mb');

  Future<void> setThreads(int? threads) => threads == null
      ? (_db.delete(_db.settings)..where((s) => s.key.equals('threads'))).go()
      : _put('threads', '$threads');

  Future<void> _put(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
