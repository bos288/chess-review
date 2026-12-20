import 'dart:convert';
import 'dart:io';

import 'package:chess_review/chesscom/chesscom_api.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/data/repositories/profile_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late AppDatabase db;
  late int requests;
  late http.Response Function() reply;
  var now = DateTime.utc(2026, 12, 20);

  ProfileRepository repo() => ProfileRepository(
    db,
    ChessComApi(
      MockClient((r) async {
        requests++;
        expect(r.url.path, '/pub/player/magnus');
        return reply();
      }),
      retryDelay: Duration.zero,
    ),
    clock: () => now,
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    requests = 0;
    now = DateTime.utc(2026, 12, 20);
    reply = () => http.Response(
      jsonEncode({
        'avatar': 'https://images.chesscomfiles.com/uploads/v1/user/1.jpeg',
        'title': 'GM',
        'country': 'https://api.chess.com/pub/country/NO',
      }),
      200,
    );
  });
  tearDown(() => db.close());

  test('fetched once, then cached for a week', () async {
    final p = await repo().profile('Magnus');
    expect(p?.title, 'GM');
    expect(p?.country, 'NO');
    expect(p?.avatarUrl, startsWith('https://images.chesscomfiles.com/'));
    await repo().profile('magnus');
    expect(requests, 1);
    now = now.add(const Duration(days: 8));
    await repo().profile('magnus');
    expect(requests, 2);
  });

  test('a failed refresh keeps the cached profile', () async {
    await repo().profile('magnus');
    now = now.add(const Duration(days: 8));
    reply = () => throw const SocketException('offline');
    expect((await repo().profile('magnus'))?.title, 'GM');
    expect((await repo().profile('magnus'))?.country, 'NO'); // from the cache
  });

  test('no profile and no network: null, no error', () async {
    reply = () => throw const SocketException('offline');
    expect(await repo().profile('magnus'), isNull);
  });

  test('a player without picture or title', () async {
    reply = () => http.Response('{"username": "magnus"}', 200);
    final p = await repo().profile('magnus');
    expect(p?.avatarUrl, isNull);
    expect(p?.title, isNull);
  });
}
