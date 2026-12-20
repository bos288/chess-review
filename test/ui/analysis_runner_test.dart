import 'dart:async';

import 'package:chess_review/analysis/game_analyzer.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/repositories/analysis_store.dart';
import 'package:chess_review/engine/uci_engine.dart';
import 'package:chess_review/ui/review/analysis_runner.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// An engine that searches forever until `stop`, and which, like
/// multistockfish, refuses to start while another is live.
class SlowProcess implements UciProcess {
  SlowProcess() {
    if (live) throw StateError('engine already live');
    live = true;
  }
  static bool live = false;

  final _out = StreamController<String>();
  int searches = 0;

  @override
  Stream<String> get output => _out.stream;

  @override
  void send(String command) {
    if (command == 'isready') scheduleMicrotask(() => _out.add('readyok'));
    if (command.startsWith('go ')) searches++;
    if (command == 'stop') {
      scheduleMicrotask(() {
        _out.add('info depth 1 score cp 5 nodes 1 pv e2e4');
        _out.add('bestmove e2e4');
      });
    }
  }

  @override
  Future<void> dispose() async {
    live = false;
    await _out.close();
  }
}

void main() {
  test('pause releases the engine so the analysis can resume', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    SlowProcess.live = false;
    final processes = <SlowProcess>[];
    final runner = AnalysisRunner(
      analyzer: GameAnalyzer(AnalysisStore(db)),
      game: ChessComGame.fromJson({
        'url': 'https://www.chess.com/game/live/7',
        'pgn': '1. e4 e5 *',
        'rules': 'chess',
        'white': {'username': 'w', 'rating': 1, 'result': 'win'},
        'black': {'username': 'b', 'rating': 1, 'result': 'resigned'},
      }),
      username: 'w',
      keepScreenOn: false,
      startEngine: () async {
        final p = SlowProcess();
        processes.add(p);
        final e = UciEngine(p);
        await e.configure(threads: 1);
        return e;
      },
    );

    await runner.start();
    await pumpEventQueue();
    expect(runner.running.value, isTrue);
    expect(processes.single.searches, 1);

    await runner.pause();
    expect(runner.running.value, isFalse);
    expect(SlowProcess.live, isFalse, reason: 'engine must be disposed');
    expect(runner.error.value, isNull);

    await runner.start();
    await pumpEventQueue();
    expect(runner.error.value, isNull);
    expect(processes, hasLength(2));
    expect(runner.running.value, isTrue);

    await runner.dispose();
    expect(SlowProcess.live, isFalse);
  });

  test('pause and resume while the engine is starting: one engine, no leak',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    SlowProcess.live = false;
    final processes = <SlowProcess>[];
    final starts = <Completer<void>>[];
    final runner = AnalysisRunner(
      analyzer: GameAnalyzer(AnalysisStore(db)),
      game: ChessComGame.fromJson({
        'url': 'https://www.chess.com/game/live/8',
        'pgn': '1. e4 e5 *',
        'rules': 'chess',
        'white': {'username': 'w', 'rating': 1, 'result': 'win'},
        'black': {'username': 'b', 'rating': 1, 'result': 'resigned'},
      }),
      username: 'w',
      keepScreenOn: false,
      startEngine: () async {
        // Each start waits to be released (like copying the network), then
        // waits for the previous engine like StockfishProcess.start does.
        final gate = Completer<void>();
        starts.add(gate);
        await gate.future;
        while (SlowProcess.live) {
          await Future<void>.delayed(Duration.zero);
        }
        final p = SlowProcess();
        processes.add(p);
        final e = UciEngine(p);
        await e.configure(threads: 1);
        return e;
      },
    );

    final first = runner.start(); // engine still starting ...
    await pumpEventQueue();
    await runner.pause(); // ... app hidden ...
    final second = runner.start(); // ... and shown again.
    await pumpEventQueue();
    starts[0].complete();
    await first;
    expect(SlowProcess.live, isFalse, reason: 'the stale engine is disposed');
    starts[1].complete();
    await second;
    await pumpEventQueue();
    expect(runner.error.value, isNull);
    expect(runner.running.value, isTrue);
    expect(processes, hasLength(2));
    expect(processes.last.searches, 1);

    await runner.dispose();
    expect(SlowProcess.live, isFalse);
  });
}
