/// The app's SQLite database (drift). Run
/// `dart run build_runner build --delete-conflicting-outputs` after editing
/// the tables to regenerate `database.g.dart`.
library;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// One cached chess.com month archive, stored as the raw JSON body.
class Archives extends Table {
  /// Lowercase chess.com username.
  TextColumn get username => text()();
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  TextColumn get json => text()();

  /// True once the month is over: the archive can no longer change, so it is
  /// never fetched again.
  BoolColumn get complete => boolean()();
  DateTimeColumn get fetchedAt => dateTime()();

  /// For least-recently-used removal (M8).
  DateTimeColumn get lastUsedAt => dateTime()();
  IntColumn get sizeBytes => integer()();

  @override
  Set<Column> get primaryKey => {username, year, month};
}

/// Usernames the user has looked up, most recent first on the home screen.
class RecentUsers extends Table {
  TextColumn get username => text()();

  /// As the user typed it, for display.
  TextColumn get displayName => text()();
  DateTimeColumn get lastUsedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {username};
}

@DriftDatabase(tables: [Archives, RecentUsers])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'chess_review'));

  @override
  int get schemaVersion => 1;
}
