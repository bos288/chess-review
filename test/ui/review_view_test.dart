import 'package:chess_review/analysis/classifier.dart';
import 'package:chess_review/analysis/game_positions.dart';
import 'package:chess_review/analysis/game_review.dart';
import 'package:chess_review/analysis/openings.dart';
import 'package:chess_review/chesscom/models.dart';
import 'package:chess_review/data/database.dart';
import 'package:chess_review/ui/review/eval_bar.dart';
import 'package:chess_review/ui/review/eval_graph.dart';
import 'package:chess_review/ui/review/move_strip.dart';
import 'package:chess_review/ui/review/review_view.dart';
import 'package:chess_review/ui/theme/app_theme.dart';
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const pgn = '1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# 1-0';

final game = ChessComGame.fromJson({
  'url': 'https://www.chess.com/game/live/1',
  'pgn': pgn,
  'rules': 'chess',
  'time_class': 'blitz',
  'white': {'username': 'alice', 'rating': 1500, 'result': 'win'},
  'black': {'username': 'bob', 'rating': 1450, 'result': 'checkmated'},
});

PositionEval ev(
  int ply, {
  int? cp,
  int? mate,
  String? best,
  String pv = '',
  String? terminal,
}) => PositionEval(
  gameId: '1',
  ply: ply,
  terminal: terminal,
  cp: cp,
  mate: mate,
  bestMove: best,
  pv: pv,
  depth: 18,
  nodes: 1000,
  secondDone: false,
);

/// 3...Nf6?? allows mate; 3...Qe7 was best.
final evals = [
  ev(0, cp: 30, best: 'e2e4', pv: 'e2e4 e7e5'),
  ev(1, cp: 30, best: 'e7e5'),
  ev(2, cp: 30, best: 'd1h5'),
  ev(3, cp: 20, best: 'b8c6'),
  ev(4, cp: 20, best: 'f1c4'),
  ev(5, cp: 20, best: 'd8e7', pv: 'd8e7 g1f3'),
  ev(6, mate: 1, best: 'h5f7', pv: 'h5f7'),
  ev(7, terminal: 'checkmate'),
];

Future<void> pumpReview(
  WidgetTester tester, {
  bool userIsWhite = true,
  void Function({required bool capture})? onMoveSound,
  double width = 1080,
  bool flipped = false,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  final positions = GamePositions.fromPgn(pgn);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: ReviewView(
          game: game,
          positions: positions,
          evals: {for (final e in evals) e.ply: e},
          review: reviewGame(positions, evals, OpeningBook.empty),
          userIsWhite: userIsWhite,
          onMoveSound: onMoveSound,
          flipped: flipped,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> startReview(WidgetTester tester) async {
  await tester.tap(find.text('Start review'));
  await tester.pumpAndSettle();
}

IconButton button(WidgetTester tester, String tooltip) => tester.widget(
  find.ancestor(of: find.byTooltip(tooltip), matching: find.byType(IconButton)),
);

void main() {
  testWidgets('opens on the summary page', (tester) async {
    await pumpReview(tester);
    expect(find.text('Accuracy'), findsNWidgets(2)); // one per player
    expect(find.text('alice'), findsWidgets);
    expect(find.text('Start review'), findsOneWidget);
    expect(find.byType(Chessboard), findsNothing);
  });

  testWidgets('the summary and the board push each other, edge to edge', (
    tester,
  ) async {
    await pumpReview(tester);
    Rect page(bool second) =>
        tester.getRect(find.byKey(ValueKey(second)).first);

    for (final button in ['Start review', 'Summary']) {
      await tester.tap(find.text(button));
      await tester.pump();
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        expect(page(true).left, moreOrLessEquals(page(false).right));
      }
      await tester.pumpAndSettle();
    }
    expect(page(false).left, 0);
    expect(find.byType(Chessboard), findsNothing);
  });

  testWidgets('the graph is out of reach of the arrow buttons', (
    tester,
  ) async {
    await pumpReview(tester);
    await startReview(tester);
    final board = tester.getRect(find.byType(Chessboard));
    expect(
      tester.getRect(find.byType(EvalGraph)).bottom,
      lessThanOrEqualTo(board.top),
    );
    expect(
      tester.getRect(find.byTooltip('Next move')).top,
      greaterThanOrEqualTo(board.bottom),
    );
  });

  testWidgets('steps through moves with the buttons and by swiping', (
    tester,
  ) async {
    await pumpReview(tester);
    await startReview(tester);
    expect(find.text('1. e4 is the best move'), findsOneWidget);
    // The coach says only the label: no evaluation, no engine line.
    expect(find.textContaining('Evaluation'), findsNothing);
    expect(find.text('0.3'), findsOneWidget); // eval bar: +0.30
    expect(button(tester, 'Previous move').onPressed, isNull);

    await tester.tap(find.byTooltip('Next move'));
    await tester.pumpAndSettle();
    expect(find.text('1... e5 is the best move'), findsOneWidget);

    await tester.fling(find.byType(Chessboard), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2. Qh5 is the best move'), findsOneWidget);

    await tester.fling(find.byType(Chessboard), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('1... e5 is the best move'), findsOneWidget);
  });

  testWidgets('the coach explains the user\'s blunder', (tester) async {
    await pumpReview(tester, userIsWhite: false);
    await startReview(tester);
    expect(
      tester.widget<Chessboard>(find.byType(Chessboard)).orientation,
      Side.black,
    );
    await tester.ensureVisible(
      find.descendant(of: find.byType(MoveStrip), matching: find.text('Nf6')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(MoveStrip), matching: find.text('Nf6')),
    );
    await tester.pumpAndSettle();
    expect(find.text('3... Nf6 is a blunder'), findsOneWidget);
    expect(find.text('This allows Qxf7#.'), findsOneWidget);
  });

  testWidgets('the move strip and the graph jump to a move', (tester) async {
    await pumpReview(tester);
    await startReview(tester);
    await tester.ensureVisible(find.text('Qxf7#'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Qxf7#'));
    await tester.pumpAndSettle();
    expect(find.text('4. Qxf7# is the best move'), findsOneWidget);
    expect(find.text('1-0'), findsOneWidget); // eval bar after mate
    expect(button(tester, 'Next move').onPressed, isNull);

    final graph = find.byType(EvalGraph);
    await tester.tapAt(tester.getTopLeft(graph) + const Offset(1, 10));
    await tester.pumpAndSettle();
    expect(find.text('1. e4 is the best move'), findsOneWidget);

    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.text('Accuracy'), findsNWidgets(2)); // one per player
  });

  testWidgets('scrolling the move strip steps the board through the moves', (
    tester,
  ) async {
    await pumpReview(tester);
    await startReview(tester);
    final strip = find.byType(MoveStrip);
    int current() => tester.widget<MoveStrip>(strip).current;
    double offCentre(String san) =>
        (tester
                    .getCenter(
                      find.descendant(of: strip, matching: find.text(san)),
                    )
                    .dx -
                tester.getCenter(strip).dx)
            .abs();

    // The board follows while the finger is still down, move by move.
    final finger = await tester.startGesture(tester.getCenter(strip));
    final seen = {current()};
    for (var i = 0; i < 60; i++) {
      await finger.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 16));
      seen.add(current());
    }
    expect(seen, [1, 2, 3, 4, 5, 6, 7]);
    await tester.pumpAndSettle();
    expect(find.text('4. Qxf7# is the best move'), findsOneWidget);
    await finger.up();
    await tester.pumpAndSettle();
    expect(current(), 7);
    expect(offCentre('Qxf7#'), lessThan(20)); // settled in the middle

    // Back a little: it settles on the move it stopped at.
    await tester.drag(strip, const Offset(90, 0));
    await tester.pumpAndSettle();
    expect(current(), inInclusiveRange(4, 6));
    expect(
      offCentre(tester.widget<MoveStrip>(strip).sans[current() - 1]),
      lessThan(20),
    );

    // A fling runs on to the first move.
    await tester.fling(strip, const Offset(300, 0), 3000);
    await tester.pumpAndSettle();
    expect(current(), 1);
  });

  testWidgets('the summary graph opens the board at the tapped move', (
    tester,
  ) async {
    await pumpReview(tester);
    final graph = find.byType(EvalGraph);
    await tester.tapAt(tester.getTopRight(graph) + const Offset(-1, 10));
    await tester.pumpAndSettle();
    expect(find.text('4. Qxf7# is the best move'), findsOneWidget);
  });

  testWidgets('a flipped review shows the board from the other side', (
    tester,
  ) async {
    await pumpReview(tester, flipped: true);
    await startReview(tester);
    expect(tester.widget<EvalBar>(find.byType(EvalBar)).whiteAtBottom, isFalse);
    expect(
      tester.widget<Chessboard>(find.byType(Chessboard)).orientation,
      Side.black,
    );
  });

  testWidgets('the summary counts every move type, in order', (tester) async {
    await pumpReview(tester);
    const order = [
      'Brilliant',
      'Great',
      'Best',
      'Excellent',
      'Good',
      'Book',
      'Inaccuracy',
      'Mistake',
      'Miss',
      'Blunder',
    ];
    final ys = [for (final t in order) tester.getTopLeft(find.text(t)).dy];
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i], greaterThan(ys[i - 1]), reason: order[i]);
    }
  });

  testWidgets('moving plays a sound, a capture its own', (tester) async {
    final played = <bool>[];
    await pumpReview(
      tester,
      onMoveSound: ({required bool capture}) => played.add(capture),
    );
    await startReview(tester); // 1. e4
    await tester.ensureVisible(
      find.descendant(of: find.byType(MoveStrip), matching: find.text('Qxf7#')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(MoveStrip), matching: find.text('Qxf7#')),
    );
    await tester.pumpAndSettle();
    expect(played, [false, true]);
  });

  testWidgets('Next jumps to the next key move of either player', (
    tester,
  ) async {
    await pumpReview(tester);
    await startReview(tester);
    const key = {
      MoveLabel.brilliant,
      MoveLabel.great,
      MoveLabel.best,
      MoveLabel.mistake,
      MoveLabel.miss,
      MoveLabel.blunder,
    };
    final review = reviewGame(
      GamePositions.fromPgn(pgn),
      evals,
      OpeningBook.empty,
    );
    int current() => tester.widget<MoveStrip>(find.byType(MoveStrip)).current;
    final expected = [
      for (var m = 1; m < review.moves.length; m++)
        if (key.contains(review.moves[m]?.label)) m + 1,
    ];
    expect(expected, isNotEmpty);
    // Each tap plays every move up to the next key move, one at a time.
    var at = current();
    for (final ply in expected) {
      await tester.tap(find.byTooltip('Next key move'));
      await tester.pump();
      final seen = [current()];
      while (current() < ply) {
        await tester.pump(const Duration(milliseconds: 280));
        seen.add(current());
      }
      expect(seen, [for (var p = at + 1; p <= ply; p++) p]);
      await tester.pumpAndSettle();
      expect(current(), ply); // stopped there
      at = ply;
    }
    final next = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Next'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(next.onPressed, isNull); // no key move left
  });

  testWidgets('the board page fits a narrow phone', (tester) async {
    await pumpReview(tester, width: 360 * 2.625);
    await startReview(tester);
    expect(tester.takeException(), isNull); // no overflow
    expect(find.byTooltip('Previous move'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('Stop halts the playback', (tester) async {
    await pumpReview(tester);
    await startReview(tester);
    int current() => tester.widget<MoveStrip>(find.byType(MoveStrip)).current;
    await tester.tap(find.byTooltip('Next key move'));
    await tester.pump();
    if (find.byTooltip('Stop').evaluate().isEmpty) return; // key move was next
    final at = current();
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump(const Duration(seconds: 2));
    expect(current(), at);
    expect(find.byTooltip('Next key move'), findsOneWidget);
  });
}
