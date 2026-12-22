import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:chess_review/chesscom/chesscom_api.dart';
import 'package:chess_review/chesscom/game_link.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/repositories/archive_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A month body with [n] standard games and one chess960 game.
String monthBody(int n, {int startId = 1}) {
  final template = (jsonDecode(
              File('test/fixtures/month_2024_01.json').readAsStringSync())
          as Map<String, dynamic>)['games'][0] as Map<String, dynamic>;
  final games = [
    for (var i = 0; i < n; i++)
      {
        ...template,
        'url': 'https://www.chess.com/game/live/${startId + i}',
        'end_time': 1700000000 + i,
      },
    {...template, 'url': 'https://www.chess.com/game/live/960', 'rules': 'chess960'},
  ];
  return jsonEncode({'games': games});
}

void main() {
  late AppDatabase db;
  late List<String> requested;
  late Map<String, http.Response Function()> routes;
  late ArchiveRepository repo;
  final now = DateTime.utc(2026, 12, 19);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    requested = [];
    routes = {};
    final api = ChessComApi(MockClient((r) async {
      requested.add(r.url.path);
      final handler = routes[r.url.path];
      return handler == null ? http.Response('', 404) : handler();
    }));
    repo = ArchiveRepository(db, api, clock: () => now);
  });

  tearDown(() => db.close());

  const archives = '/pub/player/abc/games/archives';
  const nov = '/pub/player/abc/games/2026/11';
  const dec = '/pub/player/abc/games/2026/12';
  String archiveList(List<String> months) => jsonEncode({
        'archives': [
          for (final m in months) 'https://api.chess.com/pub/player/abc/games/$m'
        ],
      });

  test('few games this month: tops up with last month, standard only', () async {
    routes[archives] =
        () => http.Response(archiveList(['2026/11', '2026/12']), 200);
    routes[dec] = () => http.Response(monthBody(3), 200);
    routes[nov] = () => http.Response(monthBody(30, startId: 100), 200);

    final r = await repo.recentGames('ABC');
    expect(r.offline, isFalse);
    expect(r.games, hasLength(33));
    expect(r.games.any((g) => g.rules == 'chess960'), isFalse);
  });

  test('enough games this month: previous month not fetched', () async {
    routes[archives] =
        () => http.Response(archiveList(['2026/11', '2026/12']), 200);
    routes[dec] = () => http.Response(monthBody(25), 200);

    final r = await repo.recentGames('abc');
    expect(r.games, hasLength(25));
    expect(requested, isNot(contains(nov)));
  });

  test('finished months come from the cache, the current month is re-fetched',
      () async {
    routes[archives] =
        () => http.Response(archiveList(['2026/11', '2026/12']), 200);
    routes[dec] = () => http.Response(monthBody(3), 200);
    routes[nov] = () => http.Response(monthBody(30, startId: 100), 200);

    await repo.recentGames('abc');
    requested.clear();
    await repo.recentGames('abc');
    expect(requested, [archives, dec]);
  });

  test('a month chess.com fails to send is skipped, not "no such player"',
      () async {
    // As seen for GothamChess in December 2026.
    http.Response broken() => http.Response(
        '{"code":0,"message":"An internal error has occurred."}', 404);
    routes[archives] =
        () => http.Response(archiveList(['2026/11', '2026/12']), 200);
    routes[dec] = broken;
    routes[nov] = () => http.Response(monthBody(5), 200);

    final r = await repo.recentGames('abc');
    expect(r.games, hasLength(5));
    expect(r.offline, isFalse);
    expect(r.missing, const ArchiveMonth(2026, 12));

    final searches = await repo
        .findGame('abc', parseGameLink('https://www.chess.com/game/live/3')!)
        .toList();
    expect(searches.last.found?.number, '3');
    final none = await repo
        .findGame('abc', parseGameLink('https://www.chess.com/game/live/77')!)
        .toList();
    expect(none.last.found, isNull);
    expect(none.last.skipped, [const ArchiveMonth(2026, 12)]);

    routes[nov] = broken;
    await db.delete(db.archives).go();
    await expectLater(repo.recentGames('abc'), throwsA(isA<ChessComError>()));
  });

  test('offline: falls back to cached games', () async {
    routes[archives] =
        () => http.Response(archiveList(['2026/11', '2026/12']), 200);
    routes[dec] = () => http.Response(monthBody(25), 200);
    await repo.recentGames('abc');

    routes[archives] = () => throw const SocketException('offline');
    final r = await repo.recentGames('abc');
    expect(r.offline, isTrue);
    expect(r.games, hasLength(25));
  });

  test('offline: a month that fails also falls back to cached games',
      () async {
    routes[archives] =
        () => http.Response(archiveList(['2026/11', '2026/12']), 200);
    routes[dec] = () => http.Response(monthBody(25), 200);
    await repo.recentGames('abc');

    routes[dec] = () => throw const SocketException('timed out');
    final r = await repo.recentGames('abc');
    expect(r.offline, isTrue);
    expect(r.games, hasLength(25));
  });

  test('a month is fetched again on the first day after it ends', () async {
    // now is 2026-12-19; fetch November as if it were 1 December, 08:00.
    final early = ArchiveRepository(db, ChessComApi(MockClient((r) async {
      requested.add(r.url.path);
      return routes[r.url.path]!();
    })), clock: () => DateTime.utc(2026, 12, 1, 8));
    routes[nov] = () => http.Response(monthBody(3), 200);
    await early.monthGames('abc', const ArchiveMonth(2026, 11));
    requested.clear();
    await repo.monthGames('abc', const ArchiveMonth(2026, 11));
    expect(requested, [nov], reason: 'not final yet when first fetched');
    requested.clear();
    await repo.monthGames('abc', const ArchiveMonth(2026, 11));
    expect(requested, isEmpty, reason: 'final once fetched a day later');
  });

  test('unknown user', () async {
    expect(repo.recentGames('nobody'), throwsA(isA<UserNotFound>()));
  });

  test('recent users, most recent first, case-insensitive', () async {
    var t = now;
    final users = ArchiveRepository(db, ChessComApi(MockClient((_) async {
      throw UnimplementedError();
    })), clock: () => t = t.add(const Duration(seconds: 1)));
    await users.rememberUser('Alice');
    await users.rememberUser('bob');
    expect(await users.recentUsers(), ['bob', 'Alice']);
    await users.rememberUser('ALICE');
    expect(await users.recentUsers(), ['ALICE', 'bob']);
  });

  group('older games', () {
    const oct = '/pub/player/abc/games/2026/10';
    setUp(() {
      routes[archives] = () => http.Response(
          archiveList(['2026/10', '2026/11', '2026/12']), 200);
      routes[oct] = () => http.Response(monthBody(2, startId: 100), 200);
      routes[nov] = () => http.Response(monthBody(2, startId: 200), 200);
      routes[dec] = () => http.Response(monthBody(2, startId: 300), 200);
    });

    test('months, newest first', () async {
      final months = await repo.months('ABC');
      expect([for (final m in months) m.path], ['2026/12', '2026/11', '2026/10']);
    });

    test('a pasted link is found by scanning back month by month', () async {
      const link = GameLink(kind: 'live', id: '101');
      final events = await repo.findGame('abc', link).toList();
      expect(events.last.found?.id, '101');
      expect(events.last.month?.path, '2026/10');
      expect(requested, [archives, dec, nov, oct]);

      // Again: finished months now come from the cache; only the current
      // month (and the archive list) are fetched.
      requested.clear();
      final again = await repo.findGame('abc', link).toList();
      expect(again.last.found?.id, '101');
      expect(requested, [archives, dec]);
    });

    test('a game that is not there, or of the other kind', () async {
      final missing =
          await repo.findGame('abc', const GameLink(kind: 'live', id: '999')).toList();
      expect(missing.last.done, isTrue);
      expect(missing.last.found, isNull);
      expect(missing.last.checked, 3);
      final daily =
          await repo.findGame('abc', const GameLink(kind: 'daily', id: '301')).toList();
      expect(daily.last.found, isNull);
    });

    test('cancelling stops the search before the next month', () async {
      late StreamSubscription<GameSearch> sub;
      sub = repo
          .findGame('abc', const GameLink(kind: 'live', id: '101'))
          .listen((e) {
        if (e.month?.path == '2026/12') unawaited(sub.cancel());
      });
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(requested, isNot(contains(nov)));
      expect(requested, isNot(contains(oct)));
    });
  });
}
