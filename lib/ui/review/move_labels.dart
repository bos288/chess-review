/// How each move label looks: our own names, marks and colours (never
/// chess.com's icons or palette; see CLAUDE.md). Badges are drawn as a
/// coloured disc with the mark (`LabelBadge`).
library;

import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';

extension MoveLabelStyle on MoveLabel {
  String get title => switch (this) {
        MoveLabel.brilliant => 'Brilliant',
        MoveLabel.great => 'Great',
        MoveLabel.best => 'Best',
        MoveLabel.excellent => 'Excellent',
        MoveLabel.good => 'Good',
        MoveLabel.book => 'Book',
        MoveLabel.inaccuracy => 'Inaccuracy',
        MoveLabel.mistake => 'Mistake',
        MoveLabel.miss => 'Miss',
        MoveLabel.blunder => 'Blunder',
      };

  /// Completes "Nf3 …" in the move panel.
  String get phrase => switch (this) {
        MoveLabel.brilliant => 'is brilliant',
        MoveLabel.great => 'is a great move',
        MoveLabel.best => 'is the best move',
        MoveLabel.excellent => 'is excellent',
        MoveLabel.good => 'is good',
        MoveLabel.book => 'is a book move',
        MoveLabel.inaccuracy => 'is an inaccuracy',
        MoveLabel.mistake => 'is a mistake',
        MoveLabel.miss => 'is a miss',
        MoveLabel.blunder => 'is a blunder',
      };

  /// Short mark shown beside a move; empty for unremarkable moves.
  String get symbol => switch (this) {
        MoveLabel.brilliant => '!!',
        MoveLabel.great => '!',
        MoveLabel.inaccuracy => '?!',
        MoveLabel.mistake => '?',
        MoveLabel.miss => '✗',
        MoveLabel.blunder => '??',
        MoveLabel.best ||
        MoveLabel.excellent ||
        MoveLabel.good ||
        MoveLabel.book =>
          '',
      };

  Color get color => switch (this) {
        MoveLabel.brilliant => const Color(0xFF8E44D9),
        MoveLabel.great => const Color(0xFF2D7FE0),
        MoveLabel.best => const Color(0xFF1E9E57),
        MoveLabel.excellent => const Color(0xFF45B36B),
        MoveLabel.good => const Color(0xFF6F9C80),
        MoveLabel.book => const Color(0xFF7A8696),
        MoveLabel.inaccuracy => const Color(0xFFD9A400),
        MoveLabel.mistake => const Color(0xFFE5761F),
        MoveLabel.miss => const Color(0xFFC2185B),
        MoveLabel.blunder => const Color(0xFFD32F2F),
      };
}
