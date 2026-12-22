/// Desktop Stockfish as a [UciProcess], for recording calibration data on
/// the development PC (the same Stockfish 19 and network as the app).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:chess_review/engine/uci_engine.dart';

class DesktopStockfish implements UciProcess {
  DesktopStockfish._(this._p) {
    _p.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(_out.add);
    _p.stderr.drain<void>();
    send('uci');
  }

  static Future<DesktopStockfish> start(String path) async =>
      DesktopStockfish._(await Process.start(path, const []));

  final Process _p;
  final _out = StreamController<String>.broadcast();

  @override
  void send(String command) => _p.stdin.writeln(command);

  @override
  Stream<String> get output => _out.stream;

  @override
  Future<void> dispose() async {
    send('quit');
    await _p.exitCode.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        _p.kill();
        return -1;
      },
    );
    await _out.close();
  }
}

/// Runs [work] on every item, [workers] at a time. Each job starts its own
/// single-threaded engine, so results don't depend on how many run together.
Future<void> inParallel<T>(
  Iterable<T> items,
  Future<void> Function(T) work, {
  int? workers,
}) async {
  final queue = items.toList();
  var next = 0;
  Future<void> worker() async {
    while (next < queue.length) {
      await work(queue[next++]);
    }
  }

  await Future.wait([
    for (var i = 0; i < (workers ?? defaultWorkers); i++) worker(),
  ]);
}

/// A bit over a third of the logical processors, so the PC stays usable.
int get defaultWorkers => (Platform.numberOfProcessors * 3 ~/ 8).clamp(1, 6);
