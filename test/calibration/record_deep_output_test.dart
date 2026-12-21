/// Records a much deeper analysis of every reference game, to measure how
/// much our labels change with search depth alone (the noise floor any
/// match with chess.com has to live with). Skipped unless STOCKFISH points
/// at the desktop engine:
///
///     STOCKFISH=<path> DEEP_NODES=8000000 \
///       flutter test test/calibration/record_deep_output_test.dart
///
/// Writes build/calibration/deep/gameNN.evals.json (not in git); games
/// already recorded are skipped. Runs one single-threaded engine per game,
/// several games at once.
library;

import 'dart:convert';
import 'dart:io';

import 'package:chess_review/analysis/game_analyzer.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/repositories/analysis_store.dart';
import 'package:chess_review/engine/engine_config.dart';
import 'package:chess_review/engine/uci_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'desktop_engine.dart';
import 'reference.dart';

final deepDir = Directory('build/calibration/deep');

void main() {
  final path = Platform.environment['STOCKFISH'];
  final nodes =
      int.tryParse(Platform.environment['DEEP_NODES'] ?? '') ?? 8000000;
  final parallel = int.tryParse(Platform.environment['PARALLEL'] ?? '') ?? 14;

  test(
    'record deep analyses',
    () async {
      deepDir.createSync(recursive: true);
      final todo = [
        for (final ref in ReferenceGame.all())
          if (!File('${deepDir.path}/${ref.name}.evals.json').existsSync()) ref,
      ];
      final settings = EngineSettings(
        engineId: engineId,
        nnueName: nnueName,
        nodeBudget: nodes,
        secondPassNodeBudget: nodes,
      );
      final watch = Stopwatch()..start();
      var next = 0;
      Future<void> worker() async {
        while (next < todo.length) {
          final ref = todo[next++];
          final db = AppDatabase(NativeDatabase.memory());
          final engine = UciEngine(await DesktopStockfish.start(path!));
          try {
            await engine.configure(threads: 1);
            final store = AnalysisStore(db);
            final analyzer = GameAnalyzer(
              store,
              settings: settings,
              secondPassWindow: (0.0, 1.0),
            );
            await analyzer
                .run(ref.game, engine, username: 'white')
                .drain<void>();
            final positions = await store.positions(ref.game.id);
            File('${deepDir.path}/${ref.name}.evals.json').writeAsStringSync(
              const JsonEncoder.withIndent(' ').convert({
                'engine': 'Stockfish 19 (desktop, official sf_19 build)',
                'network': nnueName,
                'nodes': nodes,
                'secondPassNodes': nodes,
                'threads': 1,
                'positions': [for (final p in positions) p.toJson()],
              }),
            );
            stdout.writeln(
              '${ref.name} done (${watch.elapsed.inMinutes} min, '
              '${todo.length - next} left to start)',
            );
          } finally {
            await engine.dispose();
            await db.close();
          }
        }
      }

      await Future.wait([for (var i = 0; i < parallel; i++) worker()]);
    },
    skip: path == null ? 'set STOCKFISH to the desktop engine' : false,
    timeout: Timeout.none,
  );
}
