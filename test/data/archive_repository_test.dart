import 'dart:convert';
import 'dart:io';

import 'package:chess_review/chesscom/chesscom_api.dart';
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
}
