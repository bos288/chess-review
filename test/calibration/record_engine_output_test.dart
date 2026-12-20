/// Records our engine's raw output for each reference game, with desktop
/// Stockfish 19, using the app's own analyser and node budgets. Skipped
/// unless STOCKFISH points at the engine:
///
///     STOCKFISH=C:/Users/bobby/dev/stockfish/stockfish/stockfish-windows-x86-64-universal.exe \
///       flutter test test/calibration/record_engine_output_test.dart
///
/// Games that already have a .evals.json are skipped; set RECORD_ALL=1 to
/// redo them (after changing the node budget or the engine).
///
/// Pass 2 runs on every position where the best move was played, not only
/// the app's window, so the window can be tuned from the recording. Set
/// SECOND_PASS_ONLY=1 to add missing pass-2 results to existing recordings
/// without repeating pass 1.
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

/// One thread: a node-limited single-threaded search is reproducible.
const _threads = 1;

void main() {
  final path = Platform.environment['STOCKFISH'];
  final redo = Platform.environment['RECORD_ALL'] == '1';
  final secondOnly = Platform.environment['SECOND_PASS_ONLY'] == '1';

  for (final ref in ReferenceGame.all()) {
    test(
      'record ${ref.name}',
      () async {
        final existing = ref.loadEvals();
        if (!redo && !secondOnly && existing != null) {
          markTestSkipped(
            '${ref.evalsFile.path} exists (RECORD_ALL=1 redoes it)',
          );
          return;
        }
        final db = AppDatabase(NativeDatabase.memory());
        final engine = UciEngine(await DesktopStockfish.start(path!));
        try {
          await engine.configure(threads: _threads);
          final store = AnalysisStore(db);
          final analyzer = GameAnalyzer(store, secondPassWindow: (0.0, 1.0));
          if (secondOnly && existing != null) {
            // Resume from the recording: pass 1 is complete, so only the
            // missing pass-2 positions are searched.
            await store.start(
              ref.game,
              username: 'white',
              plyCount: ref.moves.length,
            );
            await db.batch((b) => b.insertAll(db.positionEvals, existing));
          }
          final watch = Stopwatch()..start();
          await for (final p in analyzer.run(
            ref.game,
            engine,
            username: 'white',
          )) {
            if (p.done == p.total || p.done % 20 == 0) {
              stdout.writeln(
                '${ref.name}: ${p.phase.name} ${p.done}/${p.total} '
                '(${watch.elapsed.inSeconds} s)',
              );
            }
          }
          final positions = await AnalysisStore(db).positions(ref.game.id);
          const encoder = JsonEncoder.withIndent(' ');
          ref.evalsFile.writeAsStringSync(
            encoder.convert({
              'engine': 'Stockfish 19 (desktop, official sf_19 build)',
              'network': nnueName,
              'nodes': standardNodeBudget,
              'secondPassNodes': secondPassNodeBudget,
              'threads': _threads,
              'positions': [for (final p in positions) p.toJson()],
            }),
          );
          stdout.writeln(
            'wrote ${ref.evalsFile.path} in ${watch.elapsed.inSeconds} s',
          );
        } finally {
          await engine.dispose();
          await db.close();
        }
      },
      skip: path == null
          ? 'set STOCKFISH to the desktop engine to record'
          : false,
      timeout: Timeout.none,
    );
  }
}
