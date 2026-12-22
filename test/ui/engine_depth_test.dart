import 'package:chess_review/analysis/game_analyzer.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/repositories/analysis_store.dart';
import 'package:chess_review/data/settings_store.dart';
import 'package:chess_review/data/storage_manager.dart';
import 'package:chess_review/engine/engine_config.dart';
import 'package:chess_review/engine/engine_speed.dart';
import 'package:chess_review/engine/uci_engine.dart';
import 'package:chess_review/engine/uci_parser.dart';
import 'package:chess_review/providers.dart';
import 'package:chess_review/ui/format.dart';
import 'package:chess_review/ui/review/analysis_runner.dart';
import 'package:chess_review/ui/settings/settings_screen.dart';
import 'package:chess_review/ui/theme/app_theme.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Uses its whole budget at a steady speed.
class SteadyEngine implements UciEngine {
  SteadyEngine(this.nps);
  final int nps;

  @override
  Future<EngineResult> analyse(
    String fen, {
    required int nodes,
    int multiPv = 1,
  }) async => EngineResult(
    lines: [
      UciInfo(
        depth: 18,
        multiPv: 1,
        score: const UciScore.cp(20),
        pv: const ['a2a3'],
        nodes: nodes,
      ),
    ],
    bestMove: 'a2a3',
    elapsed: Duration(microseconds: nodes * 1000000 ~/ nps),
  );

  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Keeps the choice in memory: the database can't be used under a fake clock.
class _MemorySettings implements SettingsStore {
  EngineDepth depth = EngineDepth.standard;

  @override
  Future<AppSettings> load() async => AppSettings(depth: depth);

  @override
  Future<void> setDepth(EngineDepth d) async => depth = d;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Storage implements StorageManager {
  @override
  Future<StorageUsage> usage() async =>
      const StorageUsage(archiveBytes: 0, analysisBytes: 0);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  test('standard is the calibrated budget', () {
    expect(EngineDepth.standard.nodes, standardNodeBudget);
    expect(EngineDepth.standard.nodes, secondPassNodeBudget);
  });

  test('the depth and the speed per thread count are saved', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = SettingsStore(db);
    expect((await store.load()).depth, EngineDepth.standard);
    await store.setDepth(EngineDepth.deep);
    expect((await store.load()).depth, EngineDepth.deep);

    await store.setEngineSpeed(2, 500000);
    expect(await store.engineSpeed(2), 500000);
    expect(await store.engineSpeed(4), isNull);
  });

  test('the short test finds the speed', () async {
    expect(await measureSpeed(SteadyEngine(400000)), 400000);
  });

  test('an analysis reports the speed it ran at', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final speeds = <int>[];
    final runner = AnalysisRunner(
      analyzer: GameAnalyzer(AnalysisStore(db)),
      game: ChessComGame.fromJson({
        'url': 'https://www.chess.com/game/live/9',
        'pgn': '1. e4 e5 *',
        'rules': 'chess',
        'white': {'username': 'w', 'rating': 1, 'result': 'win'},
        'black': {'username': 'b', 'rating': 1, 'result': 'resigned'},
      }),
      username: 'w',
      keepScreenOn: false,
      startEngine: () async => SteadyEngine(250000),
      onSpeed: (s) async => speeds.add(s),
    );
    final finished = Future.doWhile(() async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      return speeds.isEmpty;
    });
    await runner.start();
    await finished.timeout(const Duration(seconds: 5));
    expect(runner.error.value, isNull);
    expect(speeds, [250000]);
    await runner.dispose();
    expect(speeds, hasLength(1));
  });

  test('search times', () {
    expect(formatSearchTime(0.04), 'under 0.1 s');
    expect(formatSearchTime(0.6), '0.6 s');
    expect(formatSearchTime(9.96), '10 s');
    expect(formatSearchTime(59.6), '1 min');
    expect(formatSearchTime(150), '3 min');
  });

  testWidgets('Settings shows the time per move and saves the choice', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(390, 1600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final store = _MemorySettings();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(store),
          storageManagerProvider.overrideWithValue(_Storage()),
          engineSpeedProvider.overrideWith((_) async => 500000),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const SettingsScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final d in EngineDepth.values) {
      expect(find.text(formatSearchTime(d.nodes / 500000)), findsOneWidget);
    }
    await t.tap(find.text('Deep'));
    await t.pumpAndSettle();
    expect(store.depth, EngineDepth.deep);
  });
}
