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

/// One game's analysis. Labels and accuracy are never stored: they are
/// computed from [PositionEvals] when the game is opened (CLAUDE.md).
@DataClassName('AnalysisRow')
class Analyses extends Table {
  /// [ChessComGame.id]: the number at the end of the game URL, prefixed
  /// `daily-` for daily games.
  TextColumn get gameId => text()();

  /// Lowercase username the game was opened from (board orientation).
  TextColumn get username => text()();

  /// The game's own chess.com JSON, so removing a cached archive never
  /// orphans an analysis.
  TextColumn get gameJson => text()();

  // What produced the evaluations. If any differs from the app's current
  // engine_config values, the analysis is stale.
  TextColumn get engineId => text()();
  TextColumn get nnueName => text()();
  IntColumn get nodeBudget => integer()();
  IntColumn get secondPassNodeBudget => integer()();

  /// Number of moves (plies) in the game; there are plyCount + 1 positions.
  IntColumn get plyCount => integer()();
  BoolColumn get complete => boolean().withDefault(const Constant(false))();
  BoolColumn get starred => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastUsedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {gameId};
}

/// Raw engine output for one position. Scores are from White's point of view.
class PositionEvals extends Table {
  TextColumn get gameId => text()();

  /// Index into the game's positions: 0 is the start, `plyCount` the end.
  IntColumn get ply => integer()();

  /// `checkmate` or `stalemate` for positions with no legal moves (scored
  /// without the engine); null otherwise.
  TextColumn get terminal => text().nullable()();
  IntColumn get cp => integer().nullable()();
  IntColumn get mate => integer().nullable()();
  TextColumn get bestMove => text().nullable()();

  /// Principal variation, space-separated UCI moves.
  TextColumn get pv => text().withDefault(const Constant(''))();
  IntColumn get depth => integer().withDefault(const Constant(0))();
  IntColumn get nodes => integer().withDefault(const Constant(0))();

  // Pass 2 (MultiPV 2), only for candidate positions: the best line that
  // doesn't start with the played move (White's point of view).
  BoolColumn get secondDone => boolean().withDefault(const Constant(false))();
  TextColumn get secondMove => text().nullable()();
  IntColumn get secondCp => integer().nullable()();
  IntColumn get secondMate => integer().nullable()();

  @override
  Set<Column> get primaryKey => {gameId, ply};
}

/// chess.com profiles (picture and title), refreshed weekly
/// (ProfileRepository).
class Profiles extends Table {
  /// Lowercase.
  TextColumn get username => text()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get country => text().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {username};
}

/// App settings as key/value text (see SettingsStore).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [Archives, RecentUsers, Analyses, PositionEvals, Settings, Profiles],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'chess_review'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(analyses);
        await m.createTable(positionEvals);
      }
      if (from < 3) await m.createTable(settings);
      if (from < 4) await m.createTable(profiles);
      if (from == 4) {
        await m.addColumn(profiles, profiles.country);
        // Fetched without the country: fetch again rather than wait a week.
        await delete(profiles).go();
      }
    },
  );
}
