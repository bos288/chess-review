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
    await _p.exitCode.timeout(const Duration(seconds: 5), onTimeout: () {
      _p.kill();
      return -1;
    });
    await _out.close();
  }
}
