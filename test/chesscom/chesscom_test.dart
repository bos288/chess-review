import 'dart:convert';
import 'dart:io';

import 'package:chess_review/chesscom/chesscom_api.dart';
import 'package:chess_review/chesscom/game_link.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final monthJson = File('test/fixtures/month_2024_01.json').readAsStringSync();

  group('parsing', () {
    test('month archive, newest first', () {
      final games = parseMonthGames(monthJson);
      expect(games, hasLength(3));
      expect(games.first.endTime.isAfter(games.last.endTime), isTrue);
      final g = games.firstWhere((g) => g.id == '97872578329');
      expect(
          ChessComGame.fromJson({
            'url': 'https://www.chess.com/game/daily/97872578329',
            'white': {'username': 'w'},
            'black': {'username': 'b'},
          }).id,
          'daily-97872578329',
          reason: 'live and daily games are numbered separately');
      expect(g.url, 'https://www.chess.com/game/live/97872578329');
      expect(g.isStandardChess, isTrue);
      expect(g.timeClass, TimeClass.blitz);
      expect(g.white.outcome, Outcome.win);
      expect(g.black.outcome, Outcome.loss);
      expect(g.accuracyWhite, isNotNull);
      expect(g.openingName, 'Closed Sicilian Defense Grand Prix Attack');
      expect(g.pgn, contains('[Event'));
    });

    test('variants are not standard chess', () {
      final j = jsonDecode(monthJson) as Map<String, dynamic>;
      final game = Map<String, dynamic>.from((j['games'] as List).first as Map)
        ..['rules'] = 'chess960';
      expect(ChessComGame.fromJson(game).isStandardChess, isFalse);
    });

    test('draw results', () {
      expect(
        const Player(username: 'a', rating: 1, result: 'repetition').outcome,
        Outcome.draw,
      );
      expect(
        const Player(username: 'a', rating: 1, result: 'timeout').outcome,
        Outcome.loss,
      );
    });

    test('archive months', () {
      final m = ArchiveMonth.fromUrl(
          'https://api.chess.com/pub/player/x/games/2026/01');
      expect(m, const ArchiveMonth(2026, 1));
      expect(m.path, '2026/01');
      expect(m.previous, const ArchiveMonth(2025, 12));
      expect(m.isComplete(DateTime.utc(2026, 1, 31)), isFalse);
      expect(m.isComplete(DateTime.utc(2026, 2, 1)), isTrue);
    });
  });

  group('parseGameLink', () {
    const live = GameLink(kind: 'live', id: '123456789');
    for (final text in [
      'https://www.chess.com/game/live/123456789',
      'chess.com/game/live/123456789?move=12',
      '  https://www.chess.com/live/game/123456789  ',
      'https://www.chess.com/analysis/game/live/123456789?tab=review',
      'Check out this game! https://www.chess.com/game/live/123456789',
    ]) {
      test(text.trim(), () => expect(parseGameLink(text), live));
    }
    test('daily', () {
      expect(parseGameLink('https://www.chess.com/game/daily/42')!.url,
          'https://www.chess.com/game/daily/42');
    });
    test('not a game link', () {
      expect(parseGameLink('https://www.chess.com/member/hikaru'), isNull);
      expect(parseGameLink('hello'), isNull);
    });
  });

  group('ChessComApi', () {
    test('lowercases the username and sends a User-Agent', () async {
      late http.Request seen;
      final api = ChessComApi(MockClient((r) async {
        seen = r;
        return http.Response(
          '{"archives":["https://api.chess.com/pub/player/abc/games/2026/02",'
          '"https://api.chess.com/pub/player/abc/games/2025/12"]}',
          200,
        );
      }));
      final months = await api.archives(' AbC ');
      expect(seen.url.path, '/pub/player/abc/games/archives');
      expect(seen.headers['User-Agent'], defaultUserAgent);
      expect(months, [const ArchiveMonth(2025, 12), const ArchiveMonth(2026, 2)]);
    });

    test('404 means user not found', () async {
      final api = ChessComApi(MockClient((_) async => http.Response('', 404)));
      expect(api.archives('nobody'), throwsA(isA<UserNotFound>()));
    });

    test('429 is retried with back-off', () async {
      var calls = 0;
      final api = ChessComApi(
        MockClient((_) async =>
            ++calls < 3 ? http.Response('', 429) : http.Response(monthJson, 200)),
        retryDelay: Duration.zero,
      );
      final (games, _) = await api.monthGames('x', const ArchiveMonth(2024, 1));
      expect(calls, 3);
      expect(games, hasLength(3));
    });

    test('requests never overlap', () async {
      var inFlight = 0, maxInFlight = 0;
      final api = ChessComApi(MockClient((_) async {
        maxInFlight = maxInFlight < ++inFlight ? inFlight : maxInFlight;
        await Future<void>.delayed(const Duration(milliseconds: 5));
        inFlight--;
        return http.Response(monthJson, 200);
      }));
      await Future.wait([
        for (var m = 1; m <= 4; m++)
          api.monthGames('x', ArchiveMonth(2024, m)),
      ]);
      expect(maxInFlight, 1);
    });
  });
}
