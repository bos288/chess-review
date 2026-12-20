/// The review, arranged like chess.com's Game Review in our own colours.
/// Position 0 is the summary page (graph, accuracy, label counts, "Start
/// review"); every later position is the board view: players and board
/// with the eval bar, the graph, the move strip, the selected move's
/// details, and the controls. Pure: it takes the data and holds only the
/// selected position.
library;

import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../../analysis/game_positions.dart';
import '../../analysis/game_review.dart';
import '../../analysis/see.dart';
import '../../analysis/win_probability.dart';
import '../../chesscom/models.dart';
import '../../data/database.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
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
  /// The position shown: 0 is the start (the summary page), `i` the
  /// position after move `i - 1`.
  int _ply = 0;
  late bool _whiteAtBottom = widget.userIsWhite;
  late final ChessboardController _board = ChessboardController(
    game: _boardData(math.max(_ply, 0)),
  );

  GamePositions get _g => widget.positions;

  @override
  void dispose() {
    _board.dispose();
    super.dispose();
  }

  GameData _boardData(int ply) {
    final fen = _g.fens[ply];
    Square? check;
    try {
      final pos = Chess.fromSetup(Setup.parseFen(fen));
      if (pos.isCheck) check = pos.board.kingOf(pos.turn);
    } on PositionSetupException {
      // Shown without the check highlight.
    }
    return GameData(
      fen: fen,
      lastMove: ply > 0 ? Move.parse(_g.moves[ply - 1]) : null,
      playerSide: PlayerSide.none,
      sideToMove: GamePositions.whiteToMove(fen) ? Side.white : Side.black,
      validMoves: const {},
      kingSquareInCheck: check,
    );
  }

  void _go(int ply) {
    final next = ply.clamp(0, _g.plyCount);
    if (next == _ply) return;
    setState(() => _ply = next);
    _board.updatePosition(_boardData(next));
  }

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
          : const {
              MoveLabel.mistake,
              MoveLabel.miss,
              MoveLabel.blunder,
            }.contains(r.label);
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

  EvalGraph _graph({required double height}) {
    final review = widget.review;
    return EvalGraph(
      height: height,
      whiteWins: [for (var p = 0; p <= _g.plyCount; p++) _whiteWin(p)],
      markers: {
        if (review != null)
          for (final r in review.moves)
            if (r != null && r.label.notable) r.ply + 1: r.label.color,
      },
      current: _ply,
      onSelect: (p) => _go(math.max(p, 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _ply == 0;
    return Column(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: AppDurations.enter,
            switchInCurve: appCurve,
            switchOutCurve: appCurve,
            transitionBuilder: _fadeRise,
            child: summary
                ? KeyedSubtree(
                    key: const ValueKey('summary'),
                    child: _summaryPage(context),
                  )
                : KeyedSubtree(
                    key: const ValueKey('board'),
                    child: _boardPage(context),
                  ),
          ),
        ),
        _BottomBar(
          child: AnimatedSwitcher(
            duration: AppDurations.swap,
            switchInCurve: appCurve,
            switchOutCurve: appCurve,
            child: summary
                ? FilledButton.icon(
                    key: const ValueKey('start'),
                    onPressed: _g.plyCount > 0 ? () => _go(1) : null,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start review'),
                  )
                : KeyedSubtree(key: const ValueKey('nav'), child: _controls()),
          ),
        ),
      ],
    );
  }

  Widget _summaryPage(BuildContext context) {
    final review = widget.review;
    final hasData = review != null && review.moves.any((m) => m != null);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        _graph(height: 88),
        const SizedBox(height: 16),
        if (hasData)
          SummaryCard(
            review: review,
            whiteName: widget.game.white.username,
            blackName: widget.game.black.username,
            openingName: review.opening?.name ?? widget.game.openingName,
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'The summary fills in as the analysis runs',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Widget _boardPage(BuildContext context) {
    final review = widget.review;
    final move = _ply - 1;
    final moveReview = move >= 0 ? review?.moves[move] : null;
    final fen = _g.fens[_ply];
    final whiteToMove = GamePositions.whiteToMove(fen);
    final whiteLead = _materialLead(fen);

    return LayoutBuilder(
      builder: (context, c) {
        const barWidth = 20.0;
        final boardSize = math
            .min(c.maxWidth - barWidth, c.maxHeight * 0.56)
            .floorToDouble();
        final top = _whiteAtBottom ? widget.game.black : widget.game.white;
        final bottom = _whiteAtBottom ? widget.game.white : widget.game.black;

        return Column(
          children: [
            _PlayerStrip(
              player: top,
              white: !_whiteAtBottom,
              lead: _whiteAtBottom ? -whiteLead : whiteLead,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                EvalBar(
                  whiteWin: _whiteWin(_ply) ?? 0.5,
                  text: evalBarText(
                    widget.evals[_ply],
                    whiteToMove: whiteToMove,
                  ),
                  whiteAtBottom: _whiteAtBottom,
                  height: boardSize,
                  width: barWidth,
                ),
                GestureDetector(
                  // Swipe to step through the moves.
                  onHorizontalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v < -150) _go(_ply + 1);
                    if (v > 150) _go(math.max(_ply - 1, 1));
                  },
                  child: SizedBox.square(
                    dimension: boardSize,
                    child: Stack(
                      children: [
                        Chessboard(
                          size: boardSize,
                          controller: _board,
                          orientation: _whiteAtBottom ? Side.white : Side.black,
                          shapes: _bestMoveArrow(move, moveReview),
                          settings: const ChessboardSettings(
                            colorScheme: slateBoard,
                            enableCoordinates: true,
                            showValidMoves: false,
                            animationDuration: AppDurations.swap,
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: AnimatedSwitcher(
                              duration: AppDurations.swap,
                              switchInCurve: appCurve,
                              transitionBuilder: (child, a) => FadeTransition(
                                opacity: a,
                                child: ScaleTransition(
                                  scale: Tween(begin: 0.6, end: 1.0).animate(a),
                                  child: child,
                                ),
                              ),
                              child: KeyedSubtree(
                                key: ValueKey('badge$_ply${moveReview?.label}'),
                                child: _squareBadge(
                                  move,
                                  moveReview?.label,
                                  boardSize,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            _PlayerStrip(
              player: bottom,
              white: _whiteAtBottom,
              lead: _whiteAtBottom ? whiteLead : -whiteLead,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: _graph(height: 40),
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: AnimatedSwitcher(
                  duration: AppDurations.swap,
                  switchInCurve: appCurve,
                  switchOutCurve: appCurve,
                  transitionBuilder: _fadeRise,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.topCenter,
                    children: [...previous, ?current],
                  ),
                  child: _MovePanel(
                    key: ValueKey(_ply),
                    positions: _g,
                    evals: widget.evals,
                    move: move,
                    review: moveReview,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// The move's badge on the corner of its destination square, as on
  /// chess.com's review (with our own badges).
  Widget _squareBadge(int move, MoveLabel? label, double boardSize) {
    if (move < 0 || label == null) return const SizedBox.shrink();
    final uci = _g.moves[move];
    if (uci.length < 4) return const SizedBox.shrink();
    final file = uci.codeUnitAt(2) - 97, rank = uci.codeUnitAt(3) - 49;
    final col = _whiteAtBottom ? file : 7 - file;
    final row = _whiteAtBottom ? 7 - rank : rank;
    final sq = boardSize / 8;
    final b = (sq * 0.46).clamp(16.0, 26.0);
    return Stack(
      children: [
        Positioned(
          left: ((col + 1) * sq - b * 0.7).clamp(0.0, boardSize - b),
          top: (row * sq - b * 0.3).clamp(0.0, boardSize - b),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(b * 0.3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x59000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: LabelBadge(label, size: b),
          ),
        ),
      ],
    );
  }

  /// White's material lead in pawns at [fen].
  int _materialLead(String fen) {
    try {
      return materialBalance(Setup.parseFen(fen).board, Side.white);
    } on FenException {
      return 0;
    }
  }

  Widget _controls() {
    final nextMistake = _nextError(blundersOnly: false);
    final nextBlunder = _nextError(blundersOnly: true);
    final atEnd = _ply >= _g.plyCount;
    Widget step(String tooltip, IconData icon, VoidCallback? onPressed) =>
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: IconButton(
              tooltip: tooltip,
              onPressed: onPressed,
              icon: Icon(icon, size: 28),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.raised,
                foregroundColor: AppColors.text,
                disabledBackgroundColor: AppColors.card,
                minimumSize: const Size(0, 48),
              ),
            ),
          ),
        );
    return Row(
      children: [
        IconButton(
          tooltip: 'Summary',
          icon: const Icon(Icons.summarize_outlined),
          onPressed: () => _go(0),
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
        step(
          'Previous move',
          Icons.chevron_left_rounded,
          _ply > 1 ? () => _go(_ply - 1) : null,
        ),
        step(
          'Next move',
          Icons.chevron_right_rounded,
          atEnd ? null : () => _go(_ply + 1),
        ),
        IconButton(
          tooltip: 'Last move',
          icon: const Icon(Icons.last_page_rounded),
          onPressed: atEnd ? null : () => _go(_g.plyCount),
        ),
        IconButton(
          tooltip: 'Flip board',
          icon: const Icon(Icons.swap_vert_rounded),
          onPressed: () => setState(() => _whiteAtBottom = !_whiteAtBottom),
        ),
      ],
    );
  }
}

/// The one entrance/swap motion: fade in while rising a few pixels.
Widget _fadeRise(Widget child, Animation<double> a) => FadeTransition(
  opacity: a,
  child: SlideTransition(
    position: Tween(begin: const Offset(0, 0.015), end: Offset.zero).animate(a),
    child: child,
  ),
);

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.deepest,
      border: Border(top: BorderSide(color: AppColors.hairline)),
    ),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Center(child: child),
        ),
      ),
    ),
  );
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
    icon: AnimatedOpacity(
      duration: AppDurations.press,
      opacity: target == null ? 0.3 : 1,
      child: LabelBadge(label, size: 24),
    ),
    onPressed: target == null ? null : () => onPressed(target!),
  );
}

class _PlayerStrip extends StatelessWidget {
  const _PlayerStrip({
    required this.player,
    required this.white,
    required this.lead,
  });

  final Player player;
  final bool white;

  /// This player's material lead in pawns (shown when positive).
  final int lead;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            PlayerAvatar(name: player.username, white: white),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                player.username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${player.rating}',
              style: text.bodySmall?.copyWith(
                color: AppColors.textMuted,
                fontFeatures: tabular,
              ),
            ),
            const Spacer(),
            if (lead > 0)
              Text(
                '+$lead',
                style: text.bodySmall?.copyWith(fontFeatures: tabular),
              ),
          ],
        ),
      ),
    );
  }
}

/// The selected move: its label, the evaluation before and after, the best
/// move if it wasn't played, and the engine's line from here.
class _MovePanel extends StatelessWidget {
  const _MovePanel({
    super.key,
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
    final moveName =
        '$number${GamePositions.whiteToMove(fen) ? '.' : '...'} '
        '${g.sans[move]}';
    final before = evals[move], after = evals[move + 1];
    final best = before?.bestMove;
    final bestSan =
        label != MoveLabel.book && best != null && best != g.moves[move]
        ? lineToSan(fen, best, numbered: false)
        : null;
    final line = after == null ? null : lineToSan(g.fens[move + 1], after.pv);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (label != null) ...[
                  LabelBadge(label, size: 28),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: label == null ? moveName : '$moveName '),
                        if (label != null)
                          TextSpan(
                            text: label.phrase,
                            style: TextStyle(color: label.color),
                          ),
                      ],
                    ),
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
            if (review?.reason case final reason?) ...[
              const SizedBox(height: 8),
              Text(reason, style: text.bodyMedium),
            ],
            const SizedBox(height: 8),
            Text(
              before != null && after != null
                  ? 'Evaluation ${_eval(move)} → ${_eval(move + 1)}'
                  : 'Not analysed yet',
              style: text.bodySmall?.copyWith(fontFeatures: tabular),
            ),
            if (bestSan != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const LabelBadge(MoveLabel.best, size: 20),
                  const SizedBox(width: 8),
                  Text('Best was $bestSan', style: text.bodyMedium),
                ],
              ),
            ],
            if (line != null) ...[
              const SizedBox(height: 12),
              Text('Engine line', style: text.labelMedium),
              const SizedBox(height: 4),
              Text(
                line,
                style: text.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontFeatures: tabular,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A line of UCI moves played from [fen], in SAN: "15... Nc6 16. Rd1 Qe7".
/// At most [maxPlies]; null if nothing could be read.
String? lineToSan(
  String fen,
  String uciLine, {
  int maxPlies = 10,
  bool numbered = true,
}) {
  final ucis = uciLine
      .split(' ')
      .where((s) => s.isNotEmpty)
      .take(maxPlies)
      .toList();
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
