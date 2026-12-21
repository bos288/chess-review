/// The review, arranged like chess.com's Game Review in our own colours.
/// Position 0 is the summary page (graph, accuracy, label counts, "Start
/// review"); every later position is the board view: players and board
/// with the eval bar, the graph, the move strip, the selected move's
/// details, and the controls. Pure: it takes the data and holds only the
/// selected position.
library;

import 'dart:async';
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
import '../theme/app_theme.dart';
import '../widgets/fade_rise.dart';
import 'coach_bubble.dart';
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
    this.onMoveSound,
    this.profiles = const {},
  });

  /// Players' pictures and titles by lowercase username, as they load.
  final Map<String, PlayerProfile> profiles;

  /// Called when the board steps to another position, with whether the
  /// move just shown was a capture. Null: silent.
  final void Function({required bool capture})? onMoveSound;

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

  /// Plays the moves one by one up to the next key move ("Next").
  Timer? _player;

  /// Time per move while "Next" plays: quick, but each move still lands.
  static const playStep = Duration(milliseconds: 280);

  @override
  void dispose() {
    _player?.cancel();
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

  /// Goes to [ply] at once; stops "Next" if it is playing.
  void _go(int ply) {
    _stop();
    _show(ply);
  }

  void _stop() {
    if (_player == null) return;
    _player!.cancel();
    _player = null;
    if (mounted) setState(() {});
  }

  /// Plays move after move, like tapping "next move" quickly, until the
  /// position after [target] is shown.
  void _playTo(int target) {
    _stop();
    _show(_ply + 1);
    if (_ply >= target) return;
    setState(() {
      _player = Timer.periodic(playStep, (_) {
        _show(_ply + 1);
        if (_ply >= target) _stop();
      });
    });
  }

  void _show(int ply) {
    final next = ply.clamp(0, _g.plyCount);
    if (next == _ply) return;
    if (next > 0) {
      // The move that leads to the position shown (stepping back replays
      // the earlier move's sound, as on a real board).
      widget.onMoveSound?.call(capture: _g.sans[next - 1].contains('x'));
    }
    setState(() => _ply = next);
    _board.updatePosition(_boardData(next));
  }

  /// The position after the user's next mistake (or blunder) after the one
  /// shown, if any.
  /// Moves "Next" stops at: the ones worth a look, for either player.
  static const keyLabels = {
    MoveLabel.brilliant,
    MoveLabel.great,
    MoveLabel.best,
    MoveLabel.mistake,
    MoveLabel.miss,
    MoveLabel.blunder,
  };

  /// The ply of the next key move after the current one, or null.
  int? _nextKey() {
    final moves = widget.review?.moves;
    if (moves == null) return null;
    for (var m = _ply; m < moves.length; m++) {
      if (keyLabels.contains(moves[m]?.label)) return m + 1;
    }
    return null;
  }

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
            white: widget.game.white,
            black: widget.game.black,
            whiteProfile: _profile(widget.game.white),
            blackProfile: _profile(widget.game.black),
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
    final (whiteMissing, blackMissing) = _missing(fen);

    return LayoutBuilder(
      builder: (context, c) {
        const barWidth = 20.0;
        // Everything but the board has a fixed height: coach, two player
        // strips, graph, move strip.
        const fixed = coachHeight + 2 * 44 + 44 + 44;
        final boardSize = math
            .min(c.maxWidth - barWidth, c.maxHeight - fixed)
            .clamp(160.0, double.infinity)
            .floorToDouble();
        final top = _whiteAtBottom ? widget.game.black : widget.game.white;
        final bottom = _whiteAtBottom ? widget.game.white : widget.game.black;

        return Column(
          children: [
            CoachBubble(
              moveName: move < 0 ? null : _moveName(move),
              label: moveReview?.label,
              reason: moveReview?.reason,
            ),
            _PlayerStrip(
              player: top,
              profile: _profile(top),
              white: !_whiteAtBottom,
              lead: _whiteAtBottom ? -whiteLead : whiteLead,
              // A player's captures are the other side's missing pieces.
              captured: _whiteAtBottom ? whiteMissing : blackMissing,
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
              profile: _profile(bottom),
              white: _whiteAtBottom,
              lead: _whiteAtBottom ? whiteLead : -whiteLead,
              captured: _whiteAtBottom ? blackMissing : whiteMissing,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: _graph(height: 40),
            ),
            Row(
              children: [
                _StepButton(
                  tooltip: 'Previous move',
                  icon: Icons.chevron_left_rounded,
                  onPressed: _ply > 1 ? () => _go(_ply - 1) : null,
                ),
                Expanded(
                  child: MoveStrip(
                    sans: _g.sans,
                    labels: [
                      for (var m = 0; m < _g.plyCount; m++)
                        review?.moves[m]?.label,
                    ],
                    current: _ply,
                    onSelect: _go,
                    whiteFirst: GamePositions.whiteToMove(_g.fens[0]),
                    firstMoveNumber:
                        int.tryParse(_g.fens[0].split(' ').last) ?? 1,
                  ),
                ),
                _StepButton(
                  tooltip: 'Next move',
                  icon: Icons.chevron_right_rounded,
                  onPressed: _ply >= _g.plyCount ? null : () => _go(_ply + 1),
                ),
              ],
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

  PlayerProfile? _profile(Player p) =>
      widget.profiles[p.username.toLowerCase()];

  /// "12... Nf6" for move [move].
  String _moveName(int move) {
    final fen = _g.fens[move];
    final number = int.tryParse(fen.split(' ').last) ?? 1;
    return '$number${GamePositions.whiteToMove(fen) ? '.' : '...'} '
        '${_g.sans[move]}';
  }

  /// White's and Black's pieces gone from the board at [fen].
  (Map<Role, int>, Map<Role, int>) _missing(String fen) {
    try {
      final board = Setup.parseFen(fen).board;
      return (
        missingPieces(board, Side.white),
        missingPieces(board, Side.black),
      );
    } on FenException {
      return (const {}, const {});
    }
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
    final nextKey = _nextKey();
    // Compact icons leave room for "Next" on a 360 dp phone.
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(visualDensity: VisualDensity.compact),
      ),
      child: Row(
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
          const Spacer(),
          Tooltip(
            message: _player != null ? 'Stop' : 'Next key move',
            child: FilledButton.icon(
              onPressed: _player != null
                  ? _stop
                  : nextKey == null
                  ? null
                  : () => _playTo(nextKey),
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _player != null
                    ? Icons.pause_rounded
                    : Icons.fast_forward_rounded,
                size: 20,
              ),
              label: Text(_player != null ? 'Stop' : 'Next'),
              style: FilledButton.styleFrom(minimumSize: const Size(96, 48)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Previous/next move, at the ends of the move strip.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon, size: 28),
    style: IconButton.styleFrom(
      backgroundColor: AppColors.raised,
      foregroundColor: AppColors.text,
      disabledBackgroundColor: AppColors.card,
      minimumSize: const Size(40, 40),
      fixedSize: const Size(40, 40),
      padding: EdgeInsets.zero,
    ),
  );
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
    required this.profile,
    required this.white,
    required this.lead,
    required this.captured,
  });

  /// The opponent's pieces this player has taken, by role.
  final Map<Role, int> captured;

  final Player player;
  final PlayerProfile? profile;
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
            PlayerAvatar(
              name: player.username,
              white: white,
              imageUrl: profile?.avatarUrl,
            ),
            const SizedBox(width: 8),
            if (profile?.title case final title?) ...[
              TitleBadge(title),
              const SizedBox(width: 6),
            ],
            // The name keeps its width (very long ones are cut); the
            // captured pieces get the rest.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                player.username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
            ),
            if (profile?.country case final c?
                when CountryFlag.emoji(c) != null) ...[
              const SizedBox(width: 6),
              CountryFlag(c),
            ],
            const SizedBox(width: 8),
            Text(
              '${player.rating}',
              style: text.bodySmall?.copyWith(
                color: AppColors.textMuted,
                fontFeatures: tabular,
              ),
            ),
            const SizedBox(width: 8),
            // Many captures shrink rather than cut the name short.
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _Captured(captured: captured, ofWhite: !white),
              ),
            ),
            if (lead > 0) ...[
              const SizedBox(width: 4),
              Text(
                '+$lead',
                style: text.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontFeatures: tabular,
                ),
              ),
            ],
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

/// Captured pieces, small and overlapping, grouped by kind: pawns, then
/// knights, bishops, rooks and queens.
class _Captured extends StatelessWidget {
  const _Captured({required this.captured, required this.ofWhite});

  final Map<Role, int> captured;

  /// Whether the captured pieces are White's.
  final bool ofWhite;

  static const _size = 18.0;
  static const _overlap = 7.0; // each further piece of a kind
  static const _groupGap = 2.0;

  static const _order = [
    Role.pawn,
    Role.knight,
    Role.bishop,
    Role.rook,
    Role.queen,
  ];

  @override
  Widget build(BuildContext context) {
    final groups = [
      for (final role in _order)
        if ((captured[role] ?? 0) > 0) (role, captured[role]!),
    ];
    if (groups.isEmpty) return const SizedBox.shrink();
    return Semantics(
      label:
          'Captured: ${[for (final (r, n) in groups) '$n ${r.name}'].join(', ')}',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, (role, n)) in groups.indexed) ...[
              if (i > 0) const SizedBox(width: _groupGap),
              SizedBox(
                width: _size + (n - 1) * _overlap,
                height: _size,
                child: Stack(
                  children: [
                    for (var k = 0; k < n; k++)
                      Positioned(
                        left: k * _overlap,
                        child: Image(
                          image:
                              PieceSet.cburnettAssets[PieceKind.values
                                  .firstWhere(
                                    (p) =>
                                        p.role == role &&
                                        p.side ==
                                            (ofWhite ? Side.white : Side.black),
                                  )]!,
                          width: _size,
                          height: _size,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
