/// Parsing of Stockfish's UCI output lines. Pure Dart, no engine needed.
library;

/// An engine score: either centipawns or a forced mate in [mate] moves.
///
/// The point of view is set by whoever creates it. Raw UCI scores are from
/// the side to move's view. [GameAnalyzer] stores White's view
/// (see [forWhite]).
class UciScore {
  const UciScore.cp(int this.cp) : mate = null;
  const UciScore.mate(int this.mate) : cp = null;

  /// Centipawns, or null for a mate score.
  final int? cp;

  /// Moves to mate: positive means the side this score is for mates, negative
  /// means it gets mated. `0` means the side to move is already checkmated.
  final int? mate;

  bool get isMate => mate != null;

  /// The same score from the other side's view.
  UciScore get negated => isMate ? UciScore.mate(-mate!) : UciScore.cp(-cp!);

  /// Converts a side-to-move score to White's view.
  UciScore forWhite({required bool whiteToMove}) =>
      whiteToMove ? this : negated;

  @override
  bool operator ==(Object other) =>
      other is UciScore && other.cp == cp && other.mate == mate;

  @override
  int get hashCode => Object.hash(cp, mate);

  @override
  String toString() => isMate ? 'mate $mate' : 'cp $cp';
}

/// One `info` line that carries a score and a principal variation.
class UciInfo {
  const UciInfo({
    required this.depth,
    required this.multiPv,
    required this.score,
    required this.pv,
    this.selDepth,
    this.nodes,
    this.nps,
    this.timeMs,
    this.bound,
  });

  final int depth;
  final int? selDepth;

  /// 1 for the best line, 2 for the second best, and so on.
  final int multiPv;
  final UciScore score;

  /// `lowerbound` or `upperbound` if the score is only a bound, else null.
  final String? bound;
  final int? nodes;
  final int? nps;
  final int? timeMs;

  /// Moves in UCI notation (`e2e4`, `e7e8q`).
  final List<String> pv;

  bool get isExact => bound == null;
}

/// Parses an `info` line. Returns null for lines without both a score and a
/// pv (e.g. `info string ...`, `info currmove ...`), which analysis ignores.
UciInfo? parseInfo(String line) {
  final t = line.trim().split(RegExp(r'\s+'));
  if (t.isEmpty || t.first != 'info') return null;

  int? depth, selDepth, nodes, nps, timeMs;
  var multiPv = 1;
  UciScore? score;
  String? bound;
  List<String>? pv;

  for (var i = 1; i < t.length; i++) {
    switch (t[i]) {
      case 'depth':
        depth = int.tryParse(t[++i]);
      case 'seldepth':
        selDepth = int.tryParse(t[++i]);
      case 'multipv':
        multiPv = int.tryParse(t[++i]) ?? 1;
      case 'nodes':
        nodes = int.tryParse(t[++i]);
      case 'nps':
        nps = int.tryParse(t[++i]);
      case 'time':
        timeMs = int.tryParse(t[++i]);
      case 'score':
        final kind = t[++i];
        final value = int.parse(t[++i]);
        score = kind == 'mate' ? UciScore.mate(value) : UciScore.cp(value);
        if (i + 1 < t.length &&
            (t[i + 1] == 'lowerbound' || t[i + 1] == 'upperbound')) {
          bound = t[++i];
        }
      case 'pv':
        pv = t.sublist(i + 1);
        i = t.length;
      case 'string':
        return null;
    }
  }

  if (depth == null || score == null || pv == null || pv.isEmpty) return null;
  return UciInfo(
    depth: depth,
    selDepth: selDepth,
    multiPv: multiPv,
    score: score,
    bound: bound,
    nodes: nodes,
    nps: nps,
    timeMs: timeMs,
    pv: pv,
  );
}

/// Parses `bestmove e2e4 [ponder e7e5]`. Returns the move, `(none)` when the
/// position has no legal moves, or null if [line] isn't a bestmove line.
String? parseBestMove(String line) {
  final t = line.trim().split(RegExp(r'\s+'));
  if (t.length < 2 || t.first != 'bestmove') return null;
  return t[1];
}
