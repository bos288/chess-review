/// The review layout, arranged like chess.com's Game Review but in our own
/// colours: players and board with the eval bar, the eval graph, the move
/// strip, the selected move's details (the summary at the start), and the
/// controls. Pure: it takes the data and holds only the selected position.
library;

import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../analysis/game_positions.dart';
import '../../analysis/game_review.dart';
import '../../analysis/win_probability.dart';
import '../../chesscom/models.dart';
import '../../data/database.dart';
import '../format.dart';
import 'eval_bar.dart';
import 'eval_graph.dart';
import 'move_labels.dart';
import 'move_strip.dart';
import 'summary_card.dart';

class ReviewView extends StatefulWidget {
  const ReviewView({
    super.key,
    required this.game,
    required this.positions,
    required this.evals,
    required this.review,
    required this.userIsWhite,
  });

  final ChessComGame game;
  final GamePositions positions;

  /// Stored engine output by ply.
  final Map<int, PositionEval> evals;

  /// Null while the opening book loads.
  final GameReview? review;

  /// The searched user's side: the board starts from it, and the "next
  /// mistake" buttons look at its moves.
  final bool userIsWhite;

  @override
  State<ReviewView> createState() => _ReviewViewState();
}

class _ReviewViewState extends State<ReviewView> {
  /// The position shown: 0 is the start (with the summary), `i` the
  /// position after move `i - 1`.
  int _ply = 0;
  late bool _whiteAtBottom = widget.userIsWhite;

  GamePositions get _g => widget.positions;

  void _go(int ply) => setState(() => _ply = ply.clamp(0, _g.plyCount));

  /// The position after the user's next mistake (or blunder) after the one
  /// shown, if any.
  int? _nextError({required bool blundersOnly}) {
    final moves = widget.review?.moves;
    if (moves == null) return null;
    for (var m = _ply; m < moves.length; m++) {
      final r = moves[m];
      if (r == null || r.white != widget.userIsWhite) continue;
      final hit = blundersOnly
          ? r.label == MoveLabel.blunder
          : const {MoveLabel.mistake, MoveLabel.miss, MoveLabel.blunder}
              .contains(r.label);
      if (hit) return m + 1;
    }
    return null;
  }

  double? _whiteWin(int ply) {
    final e = widget.evals[ply];
    if (e == null) return null;
    return storedWhiteWin(
      terminal: e.terminal,
      cp: e.cp,
      mate: e.mate,
      whiteToMove: GamePositions.whiteToMove(_g.fens[ply]),
    );
  }

  /// An arrow for the engine's move when the played one wasn't best.
  Set<Shape> _bestMoveArrow(int move, MoveReview? r) {
    if (move < 0 || r == null) return const {};
    const fine = {
      MoveLabel.best,
      MoveLabel.great,
      MoveLabel.brilliant,
      MoveLabel.book,
    };
    if (fine.contains(r.label)) return const {};
    final best = widget.evals[move]?.bestMove;
    if (best == null || best == _g.moves[move]) return const {};
    final m = Move.parse(best);
    if (m is! NormalMove) return const {};
    return {
      Arrow(
        color: MoveLabel.best.color.withValues(alpha: 0.85),
        orig: m.from,
        dest: m.to,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final review = widget.review;
    final move = _ply - 1;
    final moveReview = move >= 0 ? review?.moves[move] : null;
    final whiteToMove = GamePositions.whiteToMove(_g.fens[_ply]);
    final nextMistake = _nextError(blundersOnly: false);
    final nextBlunder = _nextError(blundersOnly: true);

    return LayoutBuilder(builder: (context, c) {
      const barWidth = 20.0;
      final boardSize =
          math.min(c.maxWidth - barWidth, c.maxHeight * 0.5).floorToDouble();
      final top = _whiteAtBottom ? widget.game.black : widget.game.white;
      final bottom = _whiteAtBottom ? widget.game.white : widget.game.black;

      return Column(
        children: [
          _PlayerStrip(player: top, white: !_whiteAtBottom),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EvalBar(
                whiteWin: _whiteWin(_ply) ?? 0.5,
                text: evalBarText(widget.evals[_ply], whiteToMove: whiteToMove),
                whiteAtBottom: _whiteAtBottom,
                height: boardSize,
                width: barWidth,
              ),
              GestureDetector(
                // Swipe to step through the moves.
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v < -150) _go(_ply + 1);
                  if (v > 150) _go(_ply - 1);
                },
                child: StaticChessboard(
                  size: boardSize,
                  orientation: _whiteAtBottom ? Side.white : Side.black,
                  fen: _g.fens[_ply],
                  lastMove: move >= 0 ? Move.parse(_g.moves[move]) : null,
                  shapes: _bestMoveArrow(move, moveReview),
                  settings: const StaticChessboardSettings(
                    colorScheme: ChessboardColorScheme.blue,
                    enableCoordinates: true,
                  ),
                ),
              ),
            ],
          ),
          _PlayerStrip(player: bottom, white: _whiteAtBottom),
          EvalGraph(
            whiteWins: [for (var p = 0; p <= _g.plyCount; p++) _whiteWin(p)],
            markers: {
              if (review != null)
                for (final r in review.moves)
                  if (r != null && r.label.symbol.isNotEmpty)
                    r.ply + 1: r.label.color,
            },
            current: _ply,
            onSelect: _go,
          ),
          MoveStrip(
            sans: _g.sans,
            labels: [
              for (var m = 0; m < _g.plyCount; m++) review?.moves[m]?.label,
            ],
            current: _ply,
            onSelect: _go,
            whiteFirst: GamePositions.whiteToMove(_g.fens[0]),
            firstMoveNumber: int.tryParse(_g.fens[0].split(' ').last) ?? 1,
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 8),
              children: [
                if (_ply > 0)
                  _MovePanel(
                    positions: _g,
                    evals: widget.evals,
                    move: move,
                    review: moveReview,
                  )
                else if (review != null && review.moves.any((m) => m != null))
                  SummaryCard(
                    review: review,
                    whiteName: widget.game.white.username,
                    blackName: widget.game.black.username,
                    openingName: review.opening?.name ?? widget.game.openingName,
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('The summary appears as the analysis runs.'),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  tooltip: 'Summary',
                  icon: const Icon(Icons.first_page),
                  onPressed: _ply > 0 ? () => _go(0) : null,
                ),
                IconButton(
                  tooltip: 'Previous move',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _ply > 0 ? () => _go(_ply - 1) : null,
                ),
                _JumpButton(
                  tooltip: 'Next mistake',
                  label: MoveLabel.mistake,
                  target: nextMistake,
                  onPressed: _go,
                ),
                _JumpButton(
                  tooltip: 'Next blunder',
                  label: MoveLabel.blunder,
                  target: nextBlunder,
                  onPressed: _go,
                ),
                IconButton(
                  tooltip: 'Next move',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _ply < _g.plyCount ? () => _go(_ply + 1) : null,
                ),
                IconButton(
                  tooltip: 'Last move',
                  icon: const Icon(Icons.last_page),
                  onPressed: _ply < _g.plyCount ? () => _go(_g.plyCount) : null,
                ),
                IconButton(
                  tooltip: 'Flip board',
                  icon: const Icon(Icons.swap_vert),
                  onPressed: () =>
                      setState(() => _whiteAtBottom = !_whiteAtBottom),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _JumpButton extends StatelessWidget {
  const _JumpButton({
    required this.tooltip,
    required this.label,
    required this.target,
    required this.onPressed,
  });

  final String tooltip;
  final MoveLabel label;
  final int? target;
  final ValueChanged<int> onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        icon: Opacity(
          opacity: target == null ? 0.35 : 1,
          child: LabelBadge(label, size: 24),
        ),
        onPressed: target == null ? null : () => onPressed(target!),
      );
}

class _PlayerStrip extends StatelessWidget {
  const _PlayerStrip({required this.player, required this.white});

  final Player player;
  final bool white;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: white ? evalLight : evalDark,
              border: Border.all(color: evalDark),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text(player.username, style: text.titleSmall),
          const SizedBox(width: 6),
          Text('(${player.rating})', style: text.bodySmall),
        ],
      ),
    );
  }
}

/// The selected move: its label, the evaluation before and after, the best
/// move if it wasn't played, and the engine's line from here.
class _MovePanel extends StatelessWidget {
  const _MovePanel({
    required this.positions,
    required this.evals,
    required this.move,
    required this.review,
  });

  final GamePositions positions;
  final Map<int, PositionEval> evals;
  final int move;
  final MoveReview? review;

  String _eval(int ply) {
    final e = evals[ply]!;
    return formatEval(
      terminal: e.terminal,
      cp: e.cp,
      mate: e.mate,
      whiteToMove: GamePositions.whiteToMove(positions.fens[ply]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final g = positions;
    final label = review?.label;
    final fen = g.fens[move];
    final number = int.tryParse(fen.split(' ').last) ?? 1;
    final moveName = '$number${GamePositions.whiteToMove(fen) ? '.' : '...'} '
        '${g.sans[move]}';
    final before = evals[move], after = evals[move + 1];
    final best = before?.bestMove;
    final bestSan = label != MoveLabel.book && best != null && best != g.moves[move]
        ? lineToSan(fen, best, numbered: false)
        : null;
    final line = after == null ? null : lineToSan(g.fens[move + 1], after.pv);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (label != null) ...[
                LabelBadge(label, size: 28),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  label == null ? moveName : '$moveName ${label.phrase}',
                  style: text.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (before != null && after != null)
            Text('Evaluation ${_eval(move)} → ${_eval(move + 1)}',
                style: text.bodyMedium)
          else
            Text('Not analysed yet', style: text.bodyMedium),
          if (bestSan != null) ...[
            const SizedBox(height: 4),
            Text('Best was $bestSan',
                style: text.bodyMedium?.copyWith(
                    color: MoveLabel.best.color, fontWeight: FontWeight.w600)),
          ],
          if (line != null) ...[
            const SizedBox(height: 8),
            Text('Engine line', style: text.labelMedium),
            Text(line, style: text.bodyMedium),
          ],
        ],
      ),
    );
  }
}

/// A line of UCI moves played from [fen], in SAN: "15... Nc6 16. Rd1 Qe7".
/// At most [maxPlies]; null if nothing could be read.
String? lineToSan(String fen, String uciLine,
    {int maxPlies = 10, bool numbered = true}) {
  final ucis =
      uciLine.split(' ').where((s) => s.isNotEmpty).take(maxPlies).toList();
  if (ucis.isEmpty) return null;
  Position pos;
  try {
    pos = Chess.fromSetup(Setup.parseFen(fen));
  } on PositionSetupException {
    return null;
  }
  final out = <String>[];
  for (final uci in ucis) {
    final m = Move.parse(uci);
    if (m == null || !pos.isLegal(m)) break;
    if (numbered && pos.turn == Side.white) {
      out.add('${pos.fullmoves}.');
    } else if (numbered && out.isEmpty) {
      out.add('${pos.fullmoves}...');
    }
    final (next, san) = pos.makeSan(m);
    out.add(san);
    pos = next;
  }
  return out.isEmpty ? null : out.join(' ');
}
