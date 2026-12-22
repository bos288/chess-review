/// Reads and writes stored analyses (raw engine output, never labels).
library;

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../chesscom/models.dart';
import '../../engine/engine_config.dart' as config;
import '../database.dart';

/// The engine settings an analysis was made with.
class EngineSettings {
  const EngineSettings({
    required this.engineId,
    required this.nnueName,
    required this.nodeBudget,
    required this.secondPassNodeBudget,
  });

  static const current = EngineSettings(
    engineId: config.engineId,
    nnueName: config.nnueName,
    nodeBudget: config.standardNodeBudget,
    secondPassNodeBudget: config.secondPassNodeBudget,
  );

  EngineSettings.forDepth(config.EngineDepth depth)
    : this(
        engineId: config.engineId,
        nnueName: config.nnueName,
        nodeBudget: depth.nodes,
        secondPassNodeBudget: depth.nodes,
      );

  final String engineId;
  final String nnueName;
  final int nodeBudget;
  final int secondPassNodeBudget;

  /// The level [r] was analysed at with this same engine; null if the engine
  /// or the budget is one the app no longer uses.
  config.EngineDepth? depthOf(AnalysisRow r) =>
      r.engineId == engineId &&
          r.nnueName == nnueName &&
          r.nodeBudget == r.secondPassNodeBudget
      ? config.EngineDepth.forNodes(r.nodeBudget)
      : null;

  bool matches(AnalysisRow r) =>
      r.engineId == engineId &&
      r.nnueName == nnueName &&
      r.nodeBudget == nodeBudget &&
      r.secondPassNodeBudget == secondPassNodeBudget;
}

class AnalysisStore {
  AnalysisStore(this._db, {DateTime Function()? clock})
      : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  Future<AnalysisRow?> get(String gameId) =>
      (_db.select(_db.analyses)..where((a) => a.gameId.equals(gameId)))
          .getSingleOrNull();

  Stream<AnalysisRow?> watch(String gameId) =>
      (_db.select(_db.analyses)..where((a) => a.gameId.equals(gameId)))
          .watchSingleOrNull();

  /// Ids of games with a complete analysis, for the "analysed" mark.
  Stream<Set<String>> watchCompleteIds() =>
      (_db.select(_db.analyses)..where((a) => a.complete.equals(true)))
          .watch()
          .map((rows) => {for (final r in rows) r.gameId});

  /// Games analysed from a pasted PGN, newest first, each with the player
  /// whose side it is seen from.
  Stream<List<(ChessComGame, String)>> watchPasted() =>
      (_db.select(_db.analyses)
            // Quotes inside the PGN are escaped, so only the key matches.
            ..where((a) => a.gameJson.like('%"pasted":true%'))
            ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
          .watch()
          .map((rows) => [
                for (final r in rows)
                  (
                    ChessComGame.fromJson(
                      jsonDecode(r.gameJson) as Map<String, dynamic>,
                    ),
                    r.username,
                  ),
              ]);

  /// Hands the analysis made from a pasted PGN ([pastedId]) over to the same
  /// [game] now that chess.com has published it. The game's own analysis is
  /// kept instead, unless only the pasted one is finished.
  Future<void> adoptPasted(ChessComGame game, String pastedId) =>
      _db.transaction(() async {
        final pasted = await get(pastedId);
        if (pasted == null || game.id == pastedId) return;
        final own = await get(game.id);
        if (own != null) {
          if (own.complete || !pasted.complete) return;
          await (_db.delete(_db.positionEvals)
                ..where((p) => p.gameId.equals(game.id)))
              .go();
          await (_db.delete(_db.analyses)
                ..where((a) => a.gameId.equals(game.id)))
              .go();
        }
        await (_db.update(_db.positionEvals)
              ..where((p) => p.gameId.equals(pastedId)))
            .write(PositionEvalsCompanion(gameId: Value(game.id)));
        await (_db.update(_db.analyses)
              ..where((a) => a.gameId.equals(pastedId)))
            .write(AnalysesCompanion(
          gameId: Value(game.id),
          gameJson: Value(jsonEncode(game.raw)),
          starred: Value(pasted.starred || (own?.starred ?? false)),
        ));
      });

  /// Starts (or restarts) an analysis of [game] with [settings]. Any earlier
  /// analysis of the same game and its positions are replaced, but a star
  /// is kept.
  Future<void> start(
    ChessComGame game, {
    required String username,
    required int plyCount,
    EngineSettings settings = EngineSettings.current,
  }) =>
      _db.transaction(() async {
        final old = await get(game.id);
        await (_db.delete(_db.positionEvals)
              ..where((p) => p.gameId.equals(game.id)))
            .go();
        final now = _now();
        await _db.into(_db.analyses).insertOnConflictUpdate(
              AnalysesCompanion.insert(
                gameId: game.id,
                username: username.toLowerCase(),
                gameJson: jsonEncode(game.raw),
                engineId: settings.engineId,
                nnueName: settings.nnueName,
                nodeBudget: settings.nodeBudget,
                secondPassNodeBudget: settings.secondPassNodeBudget,
                plyCount: plyCount,
                complete: const Value(false),
                starred: Value(old?.starred ?? false),
                createdAt: now,
                lastUsedAt: now,
              ),
            );
      });

  Future<List<PositionEval>> positions(String gameId) =>
      (_db.select(_db.positionEvals)
            ..where((p) => p.gameId.equals(gameId))
            ..orderBy([(p) => OrderingTerm.asc(p.ply)]))
          .get();

  Stream<List<PositionEval>> watchPositions(String gameId) =>
      (_db.select(_db.positionEvals)
            ..where((p) => p.gameId.equals(gameId))
            ..orderBy([(p) => OrderingTerm.asc(p.ply)]))
          .watch();

  /// Saves pass-1 output for one position (replacing any earlier one).
  Future<void> savePass1(PositionEvalsCompanion row) =>
      _db.into(_db.positionEvals).insertOnConflictUpdate(row);

  /// Saves pass-2 output for one position.
  Future<void> savePass2(
    String gameId,
    int ply, {
    String? secondMove,
    int? secondCp,
    int? secondMate,
  }) =>
      (_db.update(_db.positionEvals)
            ..where((p) => p.gameId.equals(gameId) & p.ply.equals(ply)))
          .write(PositionEvalsCompanion(
        secondDone: const Value(true),
        secondMove: Value(secondMove),
        secondCp: Value(secondCp),
        secondMate: Value(secondMate),
      ));

  Future<void> markComplete(String gameId) =>
      (_db.update(_db.analyses)..where((a) => a.gameId.equals(gameId)))
          .write(const AnalysesCompanion(complete: Value(true)));

  Future<void> touch(String gameId) =>
      (_db.update(_db.analyses)..where((a) => a.gameId.equals(gameId)))
          .write(AnalysesCompanion(lastUsedAt: Value(_now())));

  Future<void> setStarred(String gameId, bool starred) =>
      (_db.update(_db.analyses)..where((a) => a.gameId.equals(gameId)))
          .write(AnalysesCompanion(starred: Value(starred)));
}
