/// The calibration reference set (CLAUDE.md, "Calibration and testing"):
/// test/reference/gameNN.json holds one game's moves with chess.com's Game
/// Review labels and accuracies, entered by hand; gameNN.evals.json holds
/// our engine's raw output for it, recorded by record_engine_output_test.dart.
library;

import 'dart:convert';
import 'dart:io';

import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/data/database.dart';

class ReferenceGame {
  ReferenceGame._(
    this.name,
    this.file,
    this.moves,
    this.labels,
    this.whiteAccuracy,
    this.blackAccuracy,
    this.userIsWhite,
    this.ratings,
  );

  factory ReferenceGame.load(File file) {
    final j = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final acc = j['accuracy'] as Map<String, dynamic>;
    final moves = (j['moves'] as List).cast<String>();
    final labels = (j['labels'] as List).cast<String?>();
    if (moves.length != labels.length) {
      throw FormatException(
        '${file.path}: ${moves.length} moves, '
        '${labels.length} labels',
      );
    }
    return ReferenceGame._(
      file.uri.pathSegments.last.replaceAll('.json', ''),
      file,
      moves,
      labels,
      (acc['white'] as num).toDouble(),
      (acc['black'] as num).toDouble(),
      j['userIsWhite'] as bool? ?? true,
      ((j['whiteRating'] as int?) ?? 0, (j['blackRating'] as int?) ?? 0),
    );
  }

  /// All reference games, by file name.
  static List<ReferenceGame> all() {
    final dir = Directory('test/reference');
    if (!dir.existsSync()) return const [];
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where(
              (f) =>
                  f.path.endsWith('.json') && !f.path.endsWith('.evals.json'),
            )
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    return [for (final f in files) ReferenceGame.load(f)];
  }

  final String name;
  final File file;

  /// The game in SAN, from the starting position.
  final List<String> moves;

  /// chess.com's label for each move (our names); null where not compared.
  final List<String?> labels;
  final double whiteAccuracy;
  final double blackAccuracy;
  final bool userIsWhite;

  /// White's and Black's ratings when the game was played (0 if unknown).
  final (int, int) ratings;

  File get evalsFile => File(file.path.replaceAll('.json', '.evals.json'));

  String get pgn {
    final b = StringBuffer();
    for (var i = 0; i < moves.length; i++) {
      if (i.isEven) b.write('${i ~/ 2 + 1}. ');
      b.write('${moves[i]} ');
    }
    return b.toString().trim();
  }

  /// The game as the analyser takes it. The id is the reference's name.
  ChessComGame get game => ChessComGame.fromJson({
    'url': 'https://www.chess.com/game/live/$name',
    'pgn': pgn,
    'rules': 'chess',
    'time_class': 'rapid',
    'white': {'username': 'white', 'rating': 0, 'result': 'win'},
    'black': {'username': 'black', 'rating': 0, 'result': 'lose'},
  });

  /// Recorded engine output, or null if not recorded yet.
  List<PositionEval>? loadEvals() {
    if (!evalsFile.existsSync()) return null;
    final j = jsonDecode(evalsFile.readAsStringSync()) as Map<String, dynamic>;
    return [
      for (final p in j['positions'] as List)
        PositionEval.fromJson(p as Map<String, dynamic>),
    ];
  }
}
