/// Engine settings. Every analysis records [engineId], [nnueName] and the node
/// budget it used; if any of them changes, stored analyses become stale.
library;

import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:multistockfish/multistockfish.dart';

/// Identifies the engine build. Bump when upgrading package:multistockfish to
/// a release that changes Stockfish's search.
const engineId = 'stockfish-19/multistockfish-0.7.1';

/// The NNUE network bundled in assets/nnue/ (see tool/fetch_nnue.dart).
const nnueName = Stockfish.latestNNUE;
const nnueAssetPath = 'assets/nnue/$nnueName';

/// Development switch for the x86_64 emulator, whose Stockfish build has no
/// SIMD and evaluates the network many times slower than a phone:
/// `flutter run --dart-define=FAST_ENGINE=true` uses tiny node budgets so a
/// whole game can be analysed while testing. Never set in release builds.
const fastEngine = bool.fromEnvironment('FAST_ENGINE');

/// Nodes searched per position in pass 1. Placeholder until calibrated on the
/// mid-range Android phone (M9): the target is ~1 minute for a 40-move game
/// and roughly depth 18.
const standardNodeBudget = fastEngine ? 20000 : 1000000;

/// Nodes per position in pass 2 (MultiPV 2), which only checks the gap to the
/// second-best move.
const secondPassNodeBudget = fastEngine ? 20000 : 1000000;

/// How long the engine looks at each position, chosen in Settings. Both passes
/// use the same budget. [standard] is the one the labels were calibrated on.
enum EngineDepth {
  fast('Fast', 300000),
  standard('Standard', 1000000),
  deep('Deep', 3000000);

  const EngineDepth(this.label, this._nodes);

  final String label;
  final int _nodes;

  /// Nodes per position (a fiftieth of it with [fastEngine]).
  int get nodes => fastEngine ? _nodes ~/ 50 : _nodes;

  /// The level that searches [nodes] per position, or null.
  static EngineDepth? forNodes(int nodes) =>
      values.where((d) => d.nodes == nodes).firstOrNull;
}

/// Engine hash table size. 64 MB is safe on 3 GB phones.
const hashMb = 64;

/// 2 threads by default; 4 on phones with 8 or more cores.
int defaultThreads() =>
    Platform.numberOfProcessors >= 8 ? 4 : math.min(2, Platform.numberOfProcessors);
