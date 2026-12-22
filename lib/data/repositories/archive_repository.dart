/// chess.com games, served from the local cache where possible.
///
/// Rules (CLAUDE.md): a finished month never changes, so once cached it is
/// never fetched again; the current month is always re-fetched. Only
/// standard chess is returned.
library;

import 'package:drift/drift.dart';

import '../../chesscom/chesscom_api.dart';
import '../../chesscom/game_link.dart';
import '../../chesscom/models.dart';
import '../database.dart';

/// The home screen tops up with the previous month below this many games.
const recentGamesMinimum = 20;

/// Months [ArchiveRepository.recentGames] asks for at most, counting ones
/// chess.com fails to send.
const _monthsTried = 4;

/// How long after a month ends its archive is still re-fetched, because
/// chess.com publishes games with a delay.
const monthSettleTime = Duration(hours: 24);

class RecentGames {
  const RecentGames({
    required this.games,
    required this.offline,
    this.missing,
  });

  /// Standard-chess games, newest first.
  final List<ChessComGame> games;

  /// True if chess.com couldn't be reached and only cached games are shown.
  final bool offline;

  /// The newest month chess.com listed but failed to send, if any.
  final ArchiveMonth? missing;
}

/// Progress of [ArchiveRepository.findGame].
class GameSearch {
  const GameSearch({
    required this.checked,
    required this.total,
    this.month,
    this.found,
    this.done = false,
    this.skipped = const [],
  });

  /// Months searched so far, out of [total].
  final int checked;
  final int total;

  /// The month being searched (or where the game was found).
  final ArchiveMonth? month;
  final ChessComGame? found;
  final bool done;

  /// Months chess.com failed to send: the game may be in one of them.
  final List<ArchiveMonth> skipped;
}

class ArchiveRepository {
  ArchiveRepository(
    this._db,
    this._api, {
    DateTime Function()? clock,
    this.afterWrite,
  }) : _now = clock ?? DateTime.now;

  /// Called after a month is saved (the storage limit check).
  final Future<void> Function()? afterWrite;

  final AppDatabase _db;
  final ChessComApi _api;
  final DateTime Function() _now;

  /// The player's most recent games: their newest archive month, plus the
  /// month before if the newest has fewer than [recentGamesMinimum] games.
  /// A month chess.com itself fails on is passed over for the one before.
  ///
  /// Throws [UserNotFound] for unknown users. Other network errors fall back
  /// to whatever is cached, and rethrow only if nothing is.
  Future<RecentGames> recentGames(String username) async {
    final user = username.trim().toLowerCase();
    List<ArchiveMonth> months;
    try {
      months = await _api.archives(user);
    } on UserNotFound {
      rethrow;
    } catch (_) {
      final cached = await _cachedRecent(user);
      if (cached.isEmpty) rethrow;
      return RecentGames(games: cached, offline: true);
    }
    if (months.isEmpty) return const RecentGames(games: [], offline: false);

    try {
      final games = <ChessComGame>[];
      ArchiveMonth? missing;
      ChessComError? error;
      var loaded = 0;
      for (final month in months.reversed.take(_monthsTried)) {
        try {
          games.addAll(await monthGames(user, month));
          loaded++;
        } on ChessComError catch (e) {
          missing ??= month;
          error = e;
        }
        if (loaded == 2 || games.length >= recentGamesMinimum) break;
      }
      if (loaded == 0) throw error!;
      return RecentGames(games: games, offline: false, missing: missing);
    } on UserNotFound {
      rethrow;
    } catch (_) {
      // The list loaded but a month didn't: same fallback as above.
      final cached = await _cachedRecent(user);
      if (cached.isEmpty) rethrow;
      return RecentGames(games: cached, offline: true);
    }
  }

  /// The months the player has games in, newest first (one request).
  /// Throws [UserNotFound] for unknown users.
  Future<List<ArchiveMonth>> months(String username) async =>
      (await _api.archives(username.trim().toLowerCase())).reversed.toList();

  /// Looks for the game behind [link] in the player's archives, newest month
  /// first, one month at a time; finished months already cached cost no
  /// request. Months chess.com fails to send are skipped. Yields progress, and finally either the game or, if no month
  /// has it, a result with `found == null`. Cancel by cancelling the
  /// subscription: the search stops before the next month.
  Stream<GameSearch> findGame(String username, GameLink link) async* {
    final all = await months(username);
    final skipped = <ArchiveMonth>[];
    for (var i = 0; i < all.length; i++) {
      yield GameSearch(checked: i, total: all.length, month: all[i]);
      final List<ChessComGame> games;
      try {
        games = await monthGames(username, all[i]);
      } on ChessComError {
        skipped.add(all[i]);
        continue;
      }
      for (final g in games) {
        if (g.number == link.id && g.url.contains('/${link.kind}/')) {
          yield GameSearch(
            checked: i + 1,
            total: all.length,
            month: all[i],
            found: g,
            done: true,
          );
          return;
        }
      }
    }
    yield GameSearch(
      checked: all.length,
      total: all.length,
      done: true,
      skipped: skipped,
    );
  }

  /// Standard-chess games of one month, newest first.
  Future<List<ChessComGame>> monthGames(String username, ArchiveMonth m) async {
    final user = username.trim().toLowerCase();
    final row =
        await (_db.select(_db.archives)..where(
              (a) =>
                  a.username.equals(user) &
                  a.year.equals(m.year) &
                  a.month.equals(m.month),
            ))
            .getSingleOrNull();

    final now = _now();
    if (row != null && row.complete) {
      await _touch(user, m, now);
      return _standard(row.json);
    }

    final (_, raw) = await _api.monthGames(user, m);
    await _db
        .into(_db.archives)
        .insertOnConflictUpdate(
          ArchivesCompanion.insert(
            username: user,
            year: m.year,
            month: m.month,
            json: raw,
            // chess.com publishes with a delay, so a month only counts as
            // final (never fetched again) a day after it ended.
            complete: m.isComplete(now.toUtc().subtract(monthSettleTime)),
            fetchedAt: now,
            lastUsedAt: now,
            sizeBytes: raw.length,
          ),
        );
    try {
      await afterWrite?.call();
    } catch (_) {
      // Storage housekeeping failing mustn't lose the games just fetched.
    }
    return _standard(raw);
  }

  /// Usernames looked up before, most recent first.
  Future<List<String>> recentUsers({int limit = 8}) async {
    final rows =
        await (_db.select(_db.recentUsers)
              ..orderBy([(u) => OrderingTerm.desc(u.lastUsedAt)])
              ..limit(limit))
            .get();
    return [for (final r in rows) r.displayName];
  }

  Future<void> rememberUser(String username) => _db
      .into(_db.recentUsers)
      .insertOnConflictUpdate(
        RecentUsersCompanion.insert(
          username: username.trim().toLowerCase(),
          displayName: username.trim(),
          lastUsedAt: _now(),
        ),
      );

  Future<void> forgetUser(String username) => (_db.delete(
    _db.recentUsers,
  )..where((u) => u.username.equals(username.trim().toLowerCase()))).go();

  Future<List<ChessComGame>> _cachedRecent(String user) async {
    final rows =
        await (_db.select(_db.archives)
              ..where((a) => a.username.equals(user))
              ..orderBy([
                (a) => OrderingTerm.desc(a.year),
                (a) => OrderingTerm.desc(a.month),
              ])
              ..limit(2))
            .get();
    return [for (final r in rows) ..._standard(r.json)];
  }

  Future<void> _touch(String user, ArchiveMonth m, DateTime now) =>
      (_db.update(_db.archives)..where(
            (a) =>
                a.username.equals(user) &
                a.year.equals(m.year) &
                a.month.equals(m.month),
          ))
          .write(ArchivesCompanion(lastUsedAt: Value(now)));

  static List<ChessComGame> _standard(String raw) =>
      parseMonthGames(raw).where((g) => g.isStandardChess).toList();
}
