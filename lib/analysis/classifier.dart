/// Labels each move of an analysed game the way chess.com's Game Review does.
///
/// The rules are adapted from WintrChess (https://github.com/WintrCat/wintrchess,
/// GPL-3.0, by WintrCat) and reconciled with the decisions in CLAUDE.md. Where
/// they differ, CLAUDE.md wins:
/// - Thresholds are chess.com's published expected-points table, and "best"
///   is only the engine's own move (WintrChess also calls a loss < 0.01 best).
/// - A blunder must lose material or allow a forced mate, or it is called a
///   mistake (chess.com's published rule; WintrChess has no such check).
/// - Win probability for labels uses a curve that steepens with the mover's
///   rating ([ratedSlopeBase]); WintrChess uses one fixed curve.
/// - Great needs the best alternative to lose ≥ [greatMinGap] (as WintrChess),
///   and may be a defensive move or answer a check, but not a capture
///   (WintrChess requires not being worse afterwards).
/// - Brilliant finds the sacrifice with static exchange evaluation rather than
///   WintrChess's attacker/defender counting, and leaves out its trapped-piece
///   and counter-threat checks. The offered piece must be the one that moved,
///   or the queen, and the move the engine's own choice. Being completely
///   winning already is no bar (WintrChess: it is).
/// - Miss is ours: WintrChess has no such label.
/// All numbers live in thresholds.dart.
library;

import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';

import '../data/database.dart';
import 'game_positions.dart';
import 'see.dart';
import 'thresholds.dart';
import 'win_probability.dart';

enum MoveLabel {
  brilliant,
  great,
  best,
  excellent,
  good,
  book,
  inaccuracy,
  mistake,
  miss,
  blunder,
}

class MoveClassifier {
  MoveClassifier(
    this.game,
    this.evals, {
    required this.bookPlies,
    this.whiteRating,
    this.blackRating,
    this.tuning = ReviewTuning.standard,
  });

  /// The players' ratings: the win-probability curve depends on them.
  final int? whiteRating;
  final int? blackRating;
  final ReviewTuning tuning;

  final GamePositions game;

  /// Stored engine output by ply.
  final Map<int, PositionEval> evals;

  /// Moves `0 .. bookPlies - 1` are book.
  final int bookPlies;

  final _positions = <int, Chess>{};

  /// The label of move [ply], or null until the positions before and after
  /// it have both been evaluated.
  MoveLabel? classify(int ply) {
    if (ply < bookPlies) return MoveLabel.book;
    final before = evals[ply], after = evals[ply + 1];
    if (before == null || after == null) return null;
    if (after.terminal == 'checkmate') return MoveLabel.best;

    final white = GamePositions.whiteToMove(game.fens[ply]);
    final winBefore = moverWin(ply, ply);
    final winAfter = moverWin(ply, ply + 1);
    final loss = math.max(0.0, winBefore - winAfter);

    var label = before.bestMove == game.moves[ply]
        ? MoveLabel.best
        : _byLoss(before, after, white, loss);

    if (label == MoveLabel.best && _isGreat(ply, winBefore)) {
      label = MoveLabel.great;
    }
    if (loss <= tuning.brilliantLoss &&
        (!tuning.brilliantStrict ||
            label == MoveLabel.best ||
            label == MoveLabel.great ||
            label == MoveLabel.excellent) &&
        _isBrilliant(ply, winAfter)) {
      label = MoveLabel.brilliant;
    }
    if ((label == MoveLabel.mistake || label == MoveLabel.blunder) &&
        _isMiss(ply, winBefore, winAfter, loss)) {
      return MoveLabel.miss;
    }
    if (label == MoveLabel.blunder && !_losesMaterialOrAllowsMate(ply, after)) {
      label = MoveLabel.mistake;
    }
    return label;
  }

  /// Expected points of the player who makes move [moverPly], in the position
  /// at [ply]. Needs `evals[ply]`.
  double moverWin(int moverPly, int ply) {
    final e = evals[ply]!;
    final moverWhite = GamePositions.whiteToMove(game.fens[moverPly]);
    final w = storedWhiteWin(
      terminal: e.terminal,
      cp: e.cp,
      mate: e.mate,
      whiteToMove: GamePositions.whiteToMove(game.fens[ply]),
      slope: _slope(moverWhite),
    );
    return moverWhite ? w : 1 - w;
  }

  double _slope(bool white) =>
      tuning.slopeFor(white ? whiteRating : blackRating);

  MoveLabel _byLoss(
    PositionEval before,
    PositionEval after,
    bool white,
    double loss,
  ) {
    // Still mating: grade by how many moves longer the mate became.
    final mateBefore = _moverMate(before, white);
    final mateAfter = _moverMate(after, white);
    if (mateBefore != null &&
        mateBefore > 0 &&
        mateAfter != null &&
        mateAfter > 0) {
      final delay = mateAfter - (mateBefore - 1);
      if (delay <= 0) return MoveLabel.best;
      if (delay <= mateDelayExcellent) return MoveLabel.excellent;
      if (delay <= mateDelayGood) return MoveLabel.good;
      return MoveLabel.inaccuracy;
    }
    if (loss <= tuning.bestLoss) return MoveLabel.best;
    if (loss <= tuning.excellentLoss) return MoveLabel.excellent;
    if (loss <= tuning.goodLoss) return MoveLabel.good;
    if (loss <= tuning.inaccuracyLoss) return MoveLabel.inaccuracy;
    if (loss <= tuning.mistakeLoss) return MoveLabel.mistake;
    return MoveLabel.blunder;
  }

  /// Forced mate in moves from the mover's side: positive if they mate.
  static int? _moverMate(PositionEval e, bool white) =>
      e.mate == null ? null : (white ? e.mate : -e.mate!);

  /// Great: the best move, and every alternative is much worse.
  bool _isGreat(int ply, double winBefore) {
    final e = evals[ply]!;
    if (!e.secondDone || e.secondMove == null) return false; // no alternative
    // Pass 2 only runs inside this window, judged on the unrated curve the
    // analyzer uses to pick its positions.
    final pos = position(ply);
    final unrated = storedWhiteWin(
      terminal: null,
      cp: e.cp,
      mate: e.mate,
      whiteToMove: pos.turn == Side.white,
    );
    final moverUnrated = pos.turn == Side.white ? unrated : 1 - unrated;
    if (moverUnrated < tuning.greatWindow.$1 ||
        moverUnrated > tuning.greatWindow.$2) {
      return false;
    }
    final move = _move(ply);
    // Answering a check (chess.com allows it by default).
    if (tuning.greatSkipInCheck && pos.isCheck) return false;
    if (move.promotion == Role.queen) return false;
    // Captures, recaptures most of all, are usually the obvious move.
    if (tuning.greatSkipCaptures && pos.board.pieceAt(move.to) != null) {
      return false;
    }
    final white = pos.turn == Side.white;
    final second = storedWhiteWin(
      terminal: null,
      cp: e.secondCp,
      mate: e.secondMate,
      whiteToMove: white,
      slope: _slope(white),
    );
    final moverSecond = white ? second : 1 - second;
    if (winBefore - moverSecond < tuning.greatGap) return false;
    final san = _san(pos, e.secondMove!);
    _reasons[ply] = san == null
        ? 'The only good move: every alternative was much worse.'
        : 'The only good move. The next best, $san, would have dropped '
              'your winning chances from ${_pct(winBefore)} to '
              '${_pct(moverSecond)}.';
    return true;
  }

  /// Brilliant: a good move that leaves material the opponent can win by
  /// exchange, without ending up worse.
  bool _isBrilliant(int ply, double winAfter) {
    if (winAfter < tuning.brilliantWinAfter) return false;
    if (tuning.brilliantStrict && evals[ply]!.bestMove != game.moves[ply]) {
      return false;
    }
    final pos = position(ply);
    final move = _move(ply);
    if (pos.isCheck || move.promotion != null) return false;
    if (pos.legalMoves.values.fold(0, (n, s) => n + s.size) <= 1) return false;

    final mover = pos.turn;
    final after = pos.play(move);
    final unsafeBefore = unsafePieces(pos.board, mover).toSet();
    // Only pieces the opponent can legally take now: after a check, a piece
    // "hanging" to a capture that doesn't answer the check isn't offered.
    final captures = after.legalMoves.values.fold(
      SquareSet.empty,
      (all, dests) => all.union(dests),
    );
    final unsafeAfter = [
      for (final sq in unsafePieces(
        after.board,
        mover,
        margin: _capturedValue(pos, move),
      ))
        if (captures.has(sq)) sq,
    ];
    if (unsafeAfter.isEmpty) return false;
    // A move that rescues pieces isn't a sacrifice, unless it gives check.
    if (!after.isCheck && unsafeAfter.length < unsafeBefore.length) {
      return false;
    }
    // Pieces the opponent could already have taken on their last move were
    // sacrificed earlier; don't count them again. A piece that was attacked
    // but couldn't be taken then (say, the opponent was in check) is only
    // offered now.
    final Set<Square> unsafeEarlier;
    if (ply > 0) {
      final earlier = position(ply - 1);
      final couldTake = earlier.legalMoves.values.fold(
        SquareSet.empty,
        (all, dests) => all.union(dests),
      );
      unsafeEarlier = {
        for (final sq in unsafePieces(earlier.board, mover))
          if (couldTake.has(sq)) sq,
      };
    } else {
      unsafeEarlier = const {};
    }
    bool fresh(Square sq) {
      // The moved piece: a sacrifice only if it was safe where it stood
      // (otherwise it's fleeing or a desperado).
      if (sq == move.to) return !unsafeBefore.contains(move.from);
      return !unsafeBefore.contains(sq) || !unsafeEarlier.contains(sq);
    }

    final sacrificed = unsafeAfter.where(fresh).toList();
    if (sacrificed.isEmpty) return false;
    if (tuning.brilliantStrict &&
        !sacrificed.any(
          (sq) => sq == move.to || after.board.roleAt(sq) == Role.queen,
        )) {
      return false;
    }
    final pieces = [
      for (final sq in sacrificed)
        'the ${after.board.roleAt(sq)!.name} on ${sq.name}',
    ];
    final them = mover == Side.white ? 'Black' : 'White';
    final which = pieces.length == 1
        ? pieces.single
        : '${pieces.sublist(0, pieces.length - 1).join(', ')} and ${pieces.last}';
    _reasons[ply] =
        'A sacrifice: $which can be taken, but taking '
        '${pieces.length == 1 ? 'it' : 'them'} is bad for $them.';
    return true;
  }

  /// What the coach says about move [ply] beyond its label: why a move is
  /// brilliant or great, and what a blunder, mistake or miss gives away.
  /// Null for the rest. Valid after [classify] has labelled it.
  String? reason(int ply, MoveLabel label) => switch (label) {
    MoveLabel.brilliant || MoveLabel.great => _reasons[ply],
    MoveLabel.blunder || MoveLabel.mistake => _lossReason(ply),
    MoveLabel.miss => _missReason(ply),
    _ => null,
  };

  /// What a bad move allows, read from the engine's line after it.
  String? _lossReason(int ply) {
    final after = evals[ply + 1];
    if (after == null) return null;
    final pos = position(ply);
    final mover = pos.turn;
    final them = mover == Side.white ? 'Black' : 'White';
    final line = _playOut(pos.play(_move(ply)), after.pv, mover);
    final mate = _moverMate(after, mover == Side.white);
    if (mate != null && mate < 0) {
      final reply = line.firstSan == null
          ? ''
          : ', starting with ${line.firstSan}';
      return mate == -1
          ? 'This allows ${line.firstSan ?? 'checkmate'}.'
          : 'This allows $them to force checkmate in ${-mate}$reply.';
    }
    final had = _moverMate(evals[ply]!, mover == Side.white);
    final best = _bestSan(ply);
    String? missedMate() => had != null && had > 0 && best != null
        ? (had == 1
              ? 'This misses checkmate: $best.'
              : 'This misses a forced checkmate in $had, starting with $best.')
        : null;
    // A quick mate matters most, then lost material, then a long mate.
    if (had != null && had <= 3) {
      if (missedMate() case final m?) return m;
    }
    final start = materialBalance(pos.board, mover);
    final lost = start - line.endBalance;
    if (lost >= blunderMinMaterialLoss && line.firstSan != null) {
      final piece = line.biggestLoss;
      // Name the piece when the loss is about that piece, else "material".
      final what = piece != null && lost >= pieceValue(piece.$1) - 1
          ? _yourPiece(piece.$1)
          : 'material';
      if (line.firstCaptures && piece != null && line.firstTarget == piece.$2) {
        return 'This leaves your ${piece.$1.name} on ${piece.$2.name} to be '
            'taken: ${line.firstSan} wins it.';
      }
      return 'After ${line.firstSan}, $them wins $what.';
    }
    if (missedMate() case final m?) return m;
    final winAfter = moverWin(ply, ply + 1);
    final tail = best == null ? '' : ' $best was better.';
    if (moverWin(ply, ply) >= 0.6 && winAfter < 0.55) {
      return 'This gives away your advantage.$tail';
    }
    if (winAfter < 0.3) return 'This leaves you in a losing position.$tail';
    return 'This makes your position a lot worse.$tail';
  }

  /// What the reply to the opponent's mistake failed to take.
  String? _missReason(int ply) {
    final before = evals[ply];
    final best = _bestSan(ply);
    if (before == null || best == null) return null;
    final pos = position(ply);
    final mover = pos.turn;
    final them = mover == Side.white ? 'Black' : 'White';
    final had = _moverMate(before, mover == Side.white);
    if (had != null && had > 0) {
      return had == 1
          ? "$them's last move was a mistake. $best was checkmate."
          : "$them's last move was a mistake. $best would have forced "
                'checkmate in $had.';
    }
    final line = _playOut(pos, before.pv, mover);
    final won = line.endBalance - materialBalance(pos.board, mover);
    final piece = line.biggestGain;
    if (won >= blunderMinMaterialLoss &&
        piece != null &&
        won >= pieceValue(piece) - 1) {
      return "$them's last move was a mistake. $best would have won "
          '${piece == Role.pawn ? 'a pawn' : 'the ${piece.name}'}.';
    }
    if (won >= blunderMinMaterialLoss) {
      return '$them\'s last move was a mistake. $best would have won '
          'material.';
    }
    return '$them\'s last move was a mistake, and $best would have made '
        'the most of it.';
  }

  static String _yourPiece(Role role) =>
      role == Role.pawn ? 'a pawn' : 'your ${role.name}';

  /// The engine's best move before move [ply], in SAN.
  String? _bestSan(int ply) {
    final best = evals[ply]?.bestMove;
    return best == null ? null : _san(position(ply), best);
  }

  /// Plays the engine's [pv] from [start] for [blunderLookaheadPlies] plies
  /// and settles a pending exchange, from [side]'s point of view.
  _LineOutcome _playOut(Position start, String pv, Side side) {
    Position pos = start;
    String? firstSan;
    var firstCaptures = false;
    Square? firstTarget;
    (Role, Square)? biggestLoss;
    Role? biggestGain;
    Square? lastTo;
    final ucis = pv.split(' ').where((s) => s.isNotEmpty);
    for (final uci in ucis.take(blunderLookaheadPlies)) {
      final m = Move.parse(uci);
      if (m is! NormalMove) break;
      final move = pos.normalizeMove(m);
      if (move is! NormalMove || !pos.isLegal(move)) break;
      final victim = pos.board.pieceAt(move.to);
      if (victim != null && victim.color != pos.turn) {
        if (victim.color == side) {
          if (biggestLoss == null ||
              pieceValue(victim.role) > pieceValue(biggestLoss.$1)) {
            biggestLoss = (victim.role, move.to);
          }
        } else if (biggestGain == null ||
            pieceValue(victim.role) > pieceValue(biggestGain)) {
          biggestGain = victim.role;
        }
      }
      final (next, san) = pos.makeSan(move);
      if (firstSan == null) {
        firstSan = san;
        firstCaptures = victim != null;
        firstTarget = move.to;
      }
      pos = next;
      lastTo = move.to;
    }
    var end = materialBalance(pos.board, side);
    if (lastTo != null) {
      final pending = math.max(0, see(pos.board, lastTo, pos.turn));
      end += pos.turn == side ? pending : -pending;
    }
    return _LineOutcome(
      endBalance: end,
      firstSan: firstSan,
      firstCaptures: firstCaptures,
      firstTarget: firstTarget,
      biggestLoss: biggestLoss,
      biggestGain: biggestGain,
    );
  }

  final _reasons = <int, String>{};

  static String _pct(double win) => '${(win * 100).round()}%';

  /// [uci] (engine notation, castling as e1g1) in SAN from [pos].
  static String? _san(Position pos, String uci) {
    final m = Move.parse(uci);
    if (m is! NormalMove) return null;
    final move = pos.normalizeMove(m);
    if (!pos.isLegal(move)) return null;
    return pos.makeSan(move).$2;
  }

  /// Miss: the opponent's last move handed over a real chance, and this move
  /// gave it back, without being worse than that (then it's just a mistake).
  bool _isMiss(int ply, double winBefore, double winAfter, double loss) {
    if (ply == 0 || ply - 1 < bookPlies || loss < tuning.missLoss) {
      return false;
    }
    if (evals[ply - 1] == null) return false;
    final winStart = moverWin(ply, ply - 1);
    return winBefore - winStart >= tuning.missOpponentLoss &&
        winAfter >= winStart - tuning.missBelowStart;
  }

  /// chess.com's blunder rule: the move allows a forced mate, throws the
  /// game away by stalemate, or loses material along the engine's line.
  bool _losesMaterialOrAllowsMate(int ply, PositionEval after) {
    Position pos = position(ply);
    final mover = pos.turn;
    final mate = _moverMate(after, mover == Side.white);
    if (mate != null && mate < 0) return true;
    if (after.terminal == 'stalemate') return true;

    final start = materialBalance(pos.board, mover);
    final move = _move(ply);
    pos = pos.play(move);
    var lastTo = move.to;
    final line = after.pv.split(' ').where((s) => s.isNotEmpty);
    for (final uci in line.take(blunderLookaheadPlies)) {
      final m = Move.parse(uci);
      if (m is! NormalMove || !pos.isLegal(m)) break;
      pos = pos.play(m);
      lastTo = m.to;
    }
    // Settle an exchange the line stops in the middle of.
    final pending = math.max(0, see(pos.board, lastTo, pos.turn));
    final end =
        materialBalance(pos.board, mover) +
        (pos.turn == mover ? pending : -pending);
    return start - end >= tuning.blunderMaterial;
  }

  Chess position(int ply) =>
      _positions[ply] ??= Chess.fromSetup(Setup.parseFen(game.fens[ply]));

  NormalMove _move(int ply) => Move.parse(game.moves[ply])! as NormalMove;

  /// Value of the piece [move] captures, en passant included.
  static int _capturedValue(Position pos, NormalMove move) {
    final victim = pos.board.pieceAt(move.to);
    if (victim != null && victim.color != pos.turn) {
      return pieceValue(victim.role);
    }
    if (pos.board.pawns.has(move.from) && move.from.file != move.to.file) {
      return 1; // en passant
    }
    return 0;
  }
}

/// The engine's line played out: material at the end, its first move, and
/// the biggest piece each side loses along it.
class _LineOutcome {
  const _LineOutcome({
    required this.endBalance,
    required this.firstSan,
    required this.firstCaptures,
    required this.firstTarget,
    required this.biggestLoss,
    required this.biggestGain,
  });

  /// Material balance at the end, for the side it was played out for.
  final int endBalance;
  final String? firstSan;
  final bool firstCaptures;
  final Square? firstTarget;

  /// That side's most valuable piece taken along the line, and where.
  final (Role, Square)? biggestLoss;

  /// The opponent's most valuable piece taken along the line.
  final Role? biggestGain;
}
