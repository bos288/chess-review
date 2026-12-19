import 'engine_config.dart';
import 'nnue_installer.dart';
import 'uci_engine.dart';

/// Starts Stockfish with the full network, configured for game analysis.
/// Only one can be live at a time; dispose it when done.
Future<UciEngine> startAnalysisEngine() async {
  final nnuePath = await installNnue();
  final engine = UciEngine(await StockfishProcess.start(nnuePath: nnuePath));
  await engine.configure(threads: defaultThreads());
  return engine;
}
