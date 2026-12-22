/// Client for chess.com's public Published-Data API.
///
/// chess.com rate-limits parallel requests, so every request goes through one
/// queue and runs only after the previous one finished. A 429 response is
/// retried with exponential back-off.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

const _base = 'https://api.chess.com/pub';

/// chess.com asks automated clients to identify themselves.
const defaultUserAgent =
    'chess_review/0.1 (open-source on-device game review app; '
    'https://github.com/bos288/chess-review)';

/// chess.com usernames: letters, digits, '_' and '-', 3 to 25 characters.
final validUsername = RegExp(r'^[A-Za-z0-9_-]{3,25}$');

class UserNotFound implements Exception {
  const UserNotFound(this.username);
  final String username;
  @override
  String toString() => 'chess.com user "$username" not found';
}

class ChessComError implements Exception {
  const ChessComError(this.statusCode, this.url);
  final int statusCode;
  final String url;
  @override
  String toString() => 'chess.com returned HTTP $statusCode for $url';
}

class ChessComApi {
  ChessComApi(
    this._client, {
    this.userAgent = defaultUserAgent,
    this.maxRetries = 3,
    this.retryDelay = const Duration(seconds: 2),
    this.requestTimeout = const Duration(seconds: 30),
  });

  final http.Client _client;
  final String userAgent;
  final int maxRetries;
  final Duration retryDelay;

  /// A request with no complete response by then fails (TimeoutException),
  /// like any other network error.
  final Duration requestTimeout;

  Future<void> _queue = Future.value();

  /// Profiles have their own one-at-a-time queue, so a screenful of
  /// avatars never holds up a game list.
  Future<void> _profileQueue = Future.value();

  /// The player's monthly archives, oldest first.
  Future<List<ArchiveMonth>> archives(String username) async {
    final user = username.trim().toLowerCase();
    final body = await _get('$_base/player/$user/games/archives', user);
    final list = (body['archives'] as List).cast<String>();
    return [for (final u in list) ArchiveMonth.fromUrl(u)]..sort();
  }

  /// The player's profile: picture and title.
  Future<PlayerProfile> profile(String username) {
    final user = username.trim().toLowerCase();
    final result = _profileQueue.then(
      (_) => _fetch('$_base/player/$user', user),
    );
    _profileQueue = result.then((_) {}, onError: (_) {});
    return result.then(
      (raw) =>
          PlayerProfile.fromJson(user, jsonDecode(raw) as Map<String, dynamic>),
    );
  }

  /// Every game in one month, as chess.com returns it (all variants), plus
  /// the raw JSON for caching.
  Future<(List<ChessComGame>, String)> monthGames(
    String username,
    ArchiveMonth month,
  ) async {
    final user = username.trim().toLowerCase();
    final raw = await _getRaw('$_base/player/$user/games/${month.path}', user);
    return (parseMonthGames(raw), raw);
  }

  Future<Map<String, dynamic>> _get(String url, String user) async =>
      jsonDecode(await _getRaw(url, user)) as Map<String, dynamic>;

  /// Runs [url] after every earlier request has finished.
  Future<String> _getRaw(String url, String user) {
    final result = _queue.then((_) => _fetch(url, user));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<String> _fetch(String url, String user) async {
    for (var attempt = 0; ; attempt++) {
      // A stalled response would block every later request in the queue.
      final res = await _client
          .get(
            Uri.parse(url),
            headers: {'User-Agent': userAgent, 'Accept': 'application/json'},
          )
          .timeout(requestTimeout);
      switch (res.statusCode) {
        case 200:
          return utf8.decode(res.bodyBytes);
        // chess.com also answers 404 when its own server fails on a page of
        // a player who does exist.
        case 404 when !res.body.contains('internal error'):
          throw UserNotFound(user);
        case 429 when attempt < maxRetries:
          await Future<void>.delayed(retryDelay * (1 << attempt));
        default:
          throw ChessComError(res.statusCode, url);
      }
    }
  }
}

/// Parses a month archive body, newest game first.
List<ChessComGame> parseMonthGames(String raw) {
  final body = jsonDecode(raw) as Map<String, dynamic>;
  final games = [
    for (final g in (body['games'] as List? ?? const []))
      ChessComGame.fromJson(g as Map<String, dynamic>),
  ];
  games.sort((a, b) => b.endTime.compareTo(a.endTime));
  return games;
}
