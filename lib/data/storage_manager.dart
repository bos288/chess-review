/// Keeps the app's saved data under the storage limit (CLAUDE.md):
/// least recently used first, cached archives before analyses; starred
/// games and unfinished analyses are never removed.
library;

import 'package:drift/drift.dart';

import 'database.dart';

/// Rough bytes per stored position beyond its main line: keys, scores,
/// pass-2 fields and SQLite overhead.
const _positionOverhead = 64;

class StorageUsage {
  const StorageUsage({required this.archiveBytes, required this.analysisBytes});

  final int archiveBytes;
  final int analysisBytes;

  int get totalBytes => archiveBytes + analysisBytes;
}

class StorageManager {
  StorageManager(this._db, this._limitBytes);

  final AppDatabase _db;

  /// Read on every check, so a changed setting applies straight away.
  final Future<int> Function() _limitBytes;

  Future<StorageUsage> usage() async => StorageUsage(
        archiveBytes: await _archiveBytes(),
        analysisBytes: (await _analysisSizes()).values.fold<int>(0, (a, b) => a + b),
      );

  /// Removes data until usage is under the limit. Returns bytes freed.
  Future<int> enforce() async {
    final limit = await _limitBytes();
    var total = (await usage()).totalBytes;
    if (total <= limit) return 0;
    final start = total;

    // 1. Cached archives, least recently used first: they can be fetched again.
    final archives = await (_db.select(_db.archives)
          ..orderBy([(a) => OrderingTerm.asc(a.lastUsedAt)]))
        .get();
    for (final a in archives) {
      if (total <= limit) break;
      await (_db.delete(_db.archives)
            ..where((x) =>
                x.username.equals(a.username) &
                x.year.equals(a.year) &
                x.month.equals(a.month)))
          .go();
      total -= a.sizeBytes;
    }

    // 2. Finished, unstarred analyses, least recently used first.
    if (total > limit) {
      final sizes = await _analysisSizes();
      final removable = await (_db.select(_db.analyses)
            ..where((a) => a.complete.equals(true) & a.starred.equals(false))
            ..orderBy([(a) => OrderingTerm.asc(a.lastUsedAt)]))
          .get();
      for (final a in removable) {
        if (total <= limit) break;
        await deleteAnalysis(a.gameId);
        total -= sizes[a.gameId] ?? 0;
      }
    }
    return start - total;
  }

  Future<void> deleteAnalysis(String gameId) => _db.transaction(() async {
        await (_db.delete(_db.positionEvals)..where((p) => p.gameId.equals(gameId))).go();
        await (_db.delete(_db.analyses)..where((a) => a.gameId.equals(gameId))).go();
      });

  Future<void> clearArchives() => _db.delete(_db.archives).go();

  Future<int> _archiveBytes() async {
    final sum = _db.archives.sizeBytes.sum();
    final row = await (_db.selectOnly(_db.archives)..addColumns([sum])).getSingle();
    return row.read(sum) ?? 0;
  }

  /// Approximate bytes per analysis: the game record plus its positions.
  Future<Map<String, int>> _analysisSizes() async {
    final rows = await _db.customSelect(
      'SELECT a.game_id AS id, LENGTH(a.game_json) + '
      'COALESCE((SELECT SUM(LENGTH(p.pv) + $_positionOverhead) '
      'FROM position_evals p WHERE p.game_id = a.game_id), 0) AS size '
      'FROM analyses a',
      readsFrom: {_db.analyses, _db.positionEvals},
    ).get();
    return {for (final r in rows) r.read<String>('id'): r.read<int>('size')};
  }
}
