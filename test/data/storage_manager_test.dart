import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/settings_store.dart';
import 'package:chess_review/data/storage_manager.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  var limit = 0;
  late StorageManager storage;
  DateTime t(int day) => DateTime.utc(2026, 12, day);

  Future<void> archive(int month, int day) => db.into(db.archives).insert(
      ArchivesCompanion.insert(
        username: 'abc',
        year: 2026,
        month: month,
        json: '',
        complete: true,
        fetchedAt: t(day),
        lastUsedAt: t(day),
        sizeBytes: 3000,
      ));

  /// An analysis of 2000 bytes: a 1000-byte game and 10 positions of 100.
  Future<void> analysis(String id, int day,
      {bool complete = true, bool starred = false}) async {
    await db.into(db.analyses).insert(AnalysesCompanion.insert(
          gameId: id,
          username: 'abc',
          gameJson: 'x' * 1000,
          engineId: 'e',
          nnueName: 'n',
          nodeBudget: 1,
          secondPassNodeBudget: 1,
          plyCount: 9,
          complete: Value(complete),
          starred: Value(starred),
          createdAt: t(day),
          lastUsedAt: t(day),
        ));
    for (var p = 0; p < 10; p++) {
      await db.into(db.positionEvals).insert(PositionEvalsCompanion.insert(
          gameId: id, ply: p, pv: Value('x' * 36)));
    }
  }

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    storage = StorageManager(db, () async => limit);
    await archive(1, 1);
    await archive(2, 3);
    await analysis('old', 1);
    await analysis('starred', 2, starred: true);
    await analysis('unfinished', 1, complete: false);
    await analysis('recent', 4);
  });
  tearDown(() => db.close());

  Future<Set<String>> analysesLeft() async =>
      {for (final a in await db.select(db.analyses).get()) a.gameId};

  test('usage', () async {
    final u = await storage.usage();
    expect(u.archiveBytes, 6000);
    expect(u.analysisBytes, 8000);
  });

  test('under the limit nothing is removed', () async {
    limit = 20000;
    expect(await storage.enforce(), 0);
    expect(await analysesLeft(), hasLength(4));
  });

  test('archives go first, least recently used first', () async {
    limit = 9000;
    await storage.enforce();
    final months = [for (final a in await db.select(db.archives).get()) a.month];
    expect(months, isEmpty); // 14000 -> 11000 -> 8000
    expect(await analysesLeft(), hasLength(4));
  });

  test('then analyses, never starred or unfinished ones', () async {
    limit = 3000;
    await storage.enforce();
    expect(await db.select(db.archives).get(), isEmpty);
    expect(await analysesLeft(), {'starred', 'unfinished'});
    final orphans = await (db.select(db.positionEvals)
          ..where((p) => p.gameId.isIn(['old', 'recent'])))
        .get();
    expect(orphans, isEmpty);
  });

  test('analyses are removed oldest first and only as far as needed', () async {
    limit = 6500; // archives gone: 8000; removing "old" reaches 6000
    await storage.enforce();
    expect(await analysesLeft(), {'starred', 'unfinished', 'recent'});
  });

  test('settings round-trip', () async {
    final store = SettingsStore(db);
    expect((await store.load()).storageLimitMb, defaultStorageLimitMb);
    expect((await store.load()).threads, isNull);
    await store.setStorageLimitMb(500);
    await store.setThreads(4);
    final s = await store.load();
    expect(s.storageLimitMb, 500);
    expect(s.threads, 4);
    await store.setThreads(null);
    expect((await store.load()).threads, isNull);
    expect((await store.load()).themeMode, AppThemeMode.system);
    await store.setThemeMode(AppThemeMode.light);
    expect((await store.load()).themeMode, AppThemeMode.light);
  });
}
