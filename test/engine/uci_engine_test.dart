import 'dart:async';

import 'package:chess_review/engine/uci_engine.dart';
import 'package:chess_review/engine/uci_parser.dart';
import 'package:flutter_test/flutter_test.dart';

/// A scripted engine: answers `isready` and `go` with canned output.
class FakeProcess implements UciProcess {
  final sent = <String>[];
  final _out = StreamController<String>();

  /// Output for the next `go`. A `null` entry means "wait for stop".
  List<String?> nextSearch = [];

  @override
  Stream<String> get output => _out.stream;

  @override
  void send(String command) {
    sent.add(command);
    if (command == 'isready') {
      scheduleMicrotask(() => _out.add('readyok'));
    } else if (command.startsWith('go ')) {
      final lines = nextSearch;
      scheduleMicrotask(() {
        for (final l in lines) {
          if (l == null) return; // pause until 'stop'
          _out.add(l);
        }
      });
    } else if (command == 'stop') {
      scheduleMicrotask(() => _out.add('bestmove e2e4'));
    }
  }

  @override
  Future<void> dispose() => _out.close();
}

void main() {
  late FakeProcess proc;
  late UciEngine engine;

  setUp(() async {
    proc = FakeProcess();
    engine = UciEngine(proc);
    await engine.configure(threads: 2);
  });

  test('configure sends options then waits for readyok', () {
    expect(proc.sent, [
      'setoption name Threads value 2',
      'setoption name Hash value 64',
      'setoption name MultiPV value 1',
      'isready',
    ]);
  });

  test('analyse returns the final exact line per multipv', () async {
    proc.nextSearch = [
      'info depth 1 multipv 1 score cp 10 nodes 20 pv d2d4',
      'info depth 2 multipv 1 score cp 30 nodes 900 pv e2e4 e7e5',
      'info depth 2 multipv 1 score cp 45 lowerbound nodes 950 pv e2e4',
      'info depth 2 multipv 2 score cp 12 nodes 1000 pv d2d4',
      'bestmove e2e4 ponder e7e5',
    ];
    final r = await engine.analyse('startpos-fen', nodes: 1000, multiPv: 2);

    expect(proc.sent, containsAllInOrder([
      'setoption name MultiPV value 2',
      'isready',
      'position fen startpos-fen',
      'go nodes 1000',
    ]));
    expect(r.bestMove, 'e2e4');
    expect(r.lines.map((l) => l.multiPv), [1, 2]);
    // The bound at depth 2 doesn't replace the exact score.
    expect(r.lines[0].score, const UciScore.cp(30));
    expect(r.lines[1].score, const UciScore.cp(12));
  });

  test('position with no legal moves', () async {
    proc.nextSearch = ['info depth 0 score mate 0', 'bestmove (none)'];
    final r = await engine.analyse('mated-fen', nodes: 1000);
    expect(r.bestMove, isNull);
    expect(r.lines, isEmpty);
  });

  test('searches run one at a time', () async {
    proc.nextSearch = ['info depth 1 score cp 1 nodes 1 pv a2a3', 'bestmove a2a3'];
    final a = engine.analyse('fen-a', nodes: 1);
    final b = engine.analyse('fen-b', nodes: 1);
    await Future.wait([a, b]);
    final positions = proc.sent.where((c) => c.startsWith('position')).toList();
    expect(positions, ['position fen fen-a', 'position fen fen-b']);
    final goA = proc.sent.indexOf('position fen fen-a');
    final goB = proc.sent.indexOf('position fen fen-b');
    expect(goB, greaterThan(goA));
  });

  test('stop cancels the running search', () async {
    proc.nextSearch = ['info depth 1 score cp 1 nodes 1 pv a2a3', null];
    final f = engine.analyse('fen', nodes: 1 << 30);
    await pumpEventQueue();
    engine.stop();
    await expectLater(f, throwsA(isA<AnalysisCancelled>()));
  });

  test('stop between searches cancels the next one before it starts',
      () async {
    engine.stop();
    proc.nextSearch = ['info depth 1 score cp 1 nodes 1 pv a2a3', 'bestmove a2a3'];
    await expectLater(engine.analyse('fen', nodes: 1 << 30),
        throwsA(isA<AnalysisCancelled>()));
    expect(proc.sent.where((c) => c.startsWith('go ')), isEmpty);
    // Only that one: the search after it runs normally.
    final r = await engine.analyse('fen', nodes: 1);
    expect(r.bestMove, 'a2a3');
  });
}
