import 'dart:convert';
import 'dart:io';

import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/chesscom/pasted_game.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/repositories/analysis_store.dart';
import 'package:chess_review/ui/format.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _tags = '[Event "Live Chess"]\n[Site "Chess.com"]\n'
    '[Date "2026.12.22"]\n[White "Ann"]\n[Black "Bob_1"]\n'
    '[WhiteElo "812"]\n[BlackElo "790"]\n[TimeControl "600"]\n'
    '[EndTime "20:06:21 GMT+0000"]\n';

String _message(String pgn) {
  try {
    gameFromPgn(pgn);
  } on FormatException catch (e) {
    return e.message;
  }
  fail('accepted: $pgn');
}

void main() {
  final published =
      ((jsonDecode(File('test/fixtures/month_2024_01.json').readAsStringSync())
                  as Map<String, dynamic>)['games']
              as List)
          .cast<Map<String, dynamic>>()
          .map(ChessComGame.fromJson)
          .toList();

  test('a pasted chess.com PGN gives the same game as the published one', () {
    for (final g in published) {
      final p = gameFromPgn(g.pgn);
      expect(
        p.id,
        pastedId(
          g.white.username,
          g.black.username,
          GamePositions.fromPgn(g.pgn),
        ),
      );
      expect(p.white.username, g.white.username);
      expect(p.black.rating, g.black.rating);
      expect(p.white.outcome, g.white.outcome);
      expect(endReason(p), endReason(g));
      expect(p.timeClass, g.timeClass);
      expect(p.endTime, g.endTime);
      expect(p.openingName, g.openingName);
      expect(p.finalFen!.split(' ').first, g.finalFen!.split(' ').first);
      expect(p.chessComPlayers, isTrue);
    }
  });

  test('without a link: a stable id, and different games differ', () {
    final a = gameFromPgn('$_tags[Result "1-0"]\n\n1. e4 e5 2. Nf3 1-0');
    final b = gameFromPgn('$_tags[Result "1-0"]\n\n1. e4 e5 2. Nf3 1-0\n');
    final c = gameFromPgn('$_tags[Result "1-0"]\n\n1. e4 e5 2. Nc3 1-0');
    expect(a.id, startsWith('pgn-'));
    expect(b.id, a.id);
    expect(c.id, isNot(a.id));
    expect(a.endTime, DateTime.utc(2026, 12, 22, 20, 6, 21));
    expect(a.timeClass, TimeClass.rapid);
    expect(a.isStandardChess, isTrue);
  });

  test('everything on one line, with clocks', () {
    final g = gameFromPgn(
      '${_tags.replaceAll('\n', ' ')}[Result "0-1"] '
      '1. e4 {[%clk 0:09:58]} 1... e5 {[%clk 0:09:57]} 0-1',
    );
    expect(g.white.username, 'Ann');
    expect(g.black.outcome, Outcome.win);
  });

  test('only moves: a result is enough, names are White and Black', () {
    final g = gameFromPgn('1. e4 e5 2. Nf3 Nc6 1/2-1/2');
    expect(g.white.username, 'White');
    expect(g.white.outcome, Outcome.draw);
    expect(g.black.outcome, Outcome.draw);
    expect(g.chessComPlayers, isFalse);
  });

  test('checkmate on the board counts as the result', () {
    final g = gameFromPgn('1. f3 e5 2. g4 Qh4#');
    expect(g.black.outcome, Outcome.win);
    expect(endReason(g), 'Checkmate');
  });

  test('what cannot be analysed is refused with a reason', () {
    expect(_message('  '), contains('Paste a PGN'));
    expect(_message('hello there'), contains('No moves'));
    expect(
      _message('https://www.chess.com/game/live/123'),
      contains('link to the game'),
    );
    expect(_message('$_tags[Result "*"]\n\n1. e4 e5 *'), contains('finished'));
    expect(_message('1. e4 e5 2. Nf3'), contains('finished'));
    expect(_message('1. e4 e5 2. Ke3 1-0'), contains("can't be read"));
    expect(
      _message('[Variant "Chess960"]\n[Result "1-0"]\n\n1. e4 e5 1-0'),
      contains('standard'),
    );
  });

  test('pasted games are listed again; published ones are not', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = AnalysisStore(db);
    final pasted = gameFromPgn('$_tags[Result "1-0"]\n\n1. e4 e5 1-0');
    await store.start(pasted, username: 'Ann', plyCount: 2);
    await store.start(published.first, username: 'hikaru', plyCount: 2);
    final list = await store.watchPasted().first;
    expect(list.single.$1.id, pasted.id);
    expect(list.single.$2, 'ann');

    // Once published, the game takes its analysis over, star included.
    final p = gameFromPgn(published.last.pgn);
    await store.start(p, username: 'hikaru', plyCount: 2);
    await store.savePass1(
      PositionEvalsCompanion.insert(gameId: p.id, ply: 0),
    );
    await store.markComplete(p.id);
    await store.setStarred(p.id, true);
    await store.adoptPasted(published.last, p.id);
    final row = await store.get(published.last.id);
    expect(row!.complete && row.starred, isTrue);
    expect(await store.positions(published.last.id), hasLength(1));
    expect(await store.get(p.id), isNull);
    expect(await store.watchPasted().first, hasLength(1));

    // An unfinished analysis of its own gives way to a finished pasted one,
    // but not to another unfinished one.
    final own = published[1];
    final q = gameFromPgn(own.pgn);
    await store.start(own, username: 'hikaru', plyCount: 2);
    await store.savePass1(
      PositionEvalsCompanion.insert(gameId: own.id, ply: 0),
    );
    await store.start(q, username: 'hikaru', plyCount: 2);
    await store.adoptPasted(own, q.id);
    expect(await store.get(q.id), isNotNull);
    for (final ply in [0, 1]) {
      await store.savePass1(
        PositionEvalsCompanion.insert(gameId: q.id, ply: ply),
      );
    }
    await store.markComplete(q.id);
    await store.adoptPasted(own, q.id);
    expect((await store.get(own.id))!.complete, isTrue);
    expect(await store.positions(own.id), hasLength(2));
    expect(await store.get(q.id), isNull);
  });
}
