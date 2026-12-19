/// How each move label looks: our own names, marks, glyphs and colours
/// (never chess.com's icons or palette; see CLAUDE.md). A badge is a
/// rounded square in the label's colour holding the annotation mark, or a
/// line glyph for the quiet labels (`LabelBadge`).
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

  /// Short mark for notable moves; empty for unremarkable ones.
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
    MoveLabel.book => '',
  };

  /// True for moves worth marking in the strip and on the graph.
  bool get notable => symbol.isNotEmpty;

  /// The badge glyph for labels drawn as an icon rather than a mark.
  IconData? get icon => switch (this) {
    MoveLabel.best => Icons.adjust_rounded,
    MoveLabel.excellent => Icons.done_all_rounded,
    MoveLabel.good => Icons.done_rounded,
    MoveLabel.book => Icons.menu_book_rounded,
    MoveLabel.miss => Icons.close_rounded,
    _ => null,
  };

  Color get color => switch (this) {
    MoveLabel.brilliant => const Color(0xFF9B5DE5),
    MoveLabel.great => const Color(0xFF3D8BEB),
    MoveLabel.best => const Color(0xFF2FA866),
    MoveLabel.excellent => const Color(0xFF4FB874),
    MoveLabel.good => const Color(0xFF79A58A),
    MoveLabel.book => const Color(0xFF8A94A3),
    MoveLabel.inaccuracy => const Color(0xFFE2B33C),
    MoveLabel.mistake => const Color(0xFFE86A33),
    MoveLabel.miss => const Color(0xFFD6417A),
    MoveLabel.blunder => const Color(0xFFDB3B42),
  };

  /// Glyph colour on the badge: dark on the light yellow, white elsewhere.
  Color get onColor => this == MoveLabel.inaccuracy
      ? const Color(0xFF1B1B1D)
      : const Color(0xFFFFFFFF);
}

/// A label's badge: a rounded square in its colour with its mark or glyph.
class LabelBadge extends StatelessWidget {
  const LabelBadge(this.label, {super.key, this.size = 20});

  final MoveLabel label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label.title,
      excludeSemantics: true,
      child: _badge(label.icon),
    );
  }

  Widget _badge(IconData? icon) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: label.color,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: icon != null
          ? Icon(icon, size: size * 0.68, color: label.onColor)
          : Text(
              label.symbol,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: label.onColor,
                fontSize: size * (label.symbol.length > 1 ? 0.5 : 0.6),
                fontWeight: FontWeight.w800,
                height: 1,
                letterSpacing: -size * 0.03,
              ),
            ),
    );
  }
}
