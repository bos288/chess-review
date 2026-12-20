/// Players' pictures and titles, cached in the database and refreshed once
/// a week. A failed fetch never fails the screen: it falls back to what is
/// cached, or to no profile (the initial is shown instead).
library;

import 'package:drift/drift.dart';

import '../../chesscom/chesscom_api.dart';
import '../../chesscom/models.dart';
import '../database.dart';

const profileMaxAge = Duration(days: 7);

class ProfileRepository {
  ProfileRepository(this._db, this._api, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final ChessComApi _api;
  final DateTime Function() _now;

  Future<PlayerProfile?> profile(String username) async {
    final user = username.trim().toLowerCase();
    final row = await (_db.select(
      _db.profiles,
    )..where((p) => p.username.equals(user))).getSingleOrNull();
    final cached = row == null
        ? null
        : PlayerProfile(
            username: user,
            avatarUrl: row.avatarUrl,
            title: row.title,
            country: row.country,
          );
    if (row != null && _now().difference(row.fetchedAt) < profileMaxAge) {
      return cached;
    }
    try {
      final p = await _api.profile(user);
      await _db
          .into(_db.profiles)
          .insertOnConflictUpdate(
            ProfilesCompanion.insert(
              username: user,
              avatarUrl: Value(p.avatarUrl),
              title: Value(p.title),
              country: Value(p.country),
              fetchedAt: _now(),
            ),
          );
      return p;
    } catch (_) {
      return cached;
    }
  }
}
