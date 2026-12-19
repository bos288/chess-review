/// The evaluation graph: White's share of the game over time, with dots
/// for notable moves. Tap or drag to jump to a position.
library;

import 'package:material_ui/material_ui.dart';

import 'eval_bar.dart';

class EvalGraph extends StatelessWidget {
  const EvalGraph({
    super.key,
    required this.whiteWins,
    required this.markers,
    required this.current,
    required this.onSelect,
    this.height = 56,
  });

  /// White's expected points at each position; null where not evaluated.
  final List<double?> whiteWins;

  /// Dot colour by position index (the position after a notable move).
  final Map<int, Color> markers;
  final int current;
  final ValueChanged<int> onSelect;
  final double height;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return LayoutBuilder(builder: (context, c) {
      final width = c.maxWidth;
      int indexAt(double dx) {
        final n = whiteWins.length;
        if (n <= 1 || width <= 0) return 0;
        return (dx / width * (n - 1)).round().clamp(0, n - 1);
      }

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => onSelect(indexAt(d.localPosition.dx)),
        onHorizontalDragUpdate: (d) => onSelect(indexAt(d.localPosition.dx)),
        child: Semantics(
          label: 'Evaluation graph',
          child: CustomPaint(
            size: Size(width, height),
            painter: _GraphPainter(whiteWins, markers, current, accent),
          ),
        ),
      );
    });
  }
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.wins, this.markers, this.current, this.accent);

  final List<double?> wins;
  final Map<int, Color> markers;
  final int current;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = evalDark);
    final n = wins.length;
    if (n == 0) return;
    double x(int i) => n == 1 ? 0 : w * i / (n - 1);

    // Unevaluated positions repeat the last known value.
    var last = 0.5;
    final points = [
      for (var i = 0; i < n; i++) Offset(x(i), h * (1 - (last = wins[i] ?? last))),
    ];
    final area = Path()..moveTo(0, h);
    for (final p in points) {
      area.lineTo(p.dx, p.dy);
    }
    area
      ..lineTo(points.last.dx, h)
      ..close();
    canvas.drawPath(area, Paint()..color = evalLight);
    canvas.drawLine(Offset(0, h / 2), Offset(w, h / 2),
        Paint()..color = const Color(0x80808080));

    final cx = x(current.clamp(0, n - 1));
    canvas.drawLine(Offset(cx, 0), Offset(cx, h),
        Paint()
          ..color = accent
          ..strokeWidth = 2);
    for (final e in markers.entries) {
      if (e.key < 0 || e.key >= n) continue;
      canvas.drawCircle(points[e.key], 4, Paint()..color = evalDark);
      canvas.drawCircle(points[e.key], 3, Paint()..color = e.value);
    }
  }

  @override
  bool shouldRepaint(_GraphPainter old) =>
      old.wins != wins ||
      old.markers != markers ||
      old.current != current ||
      old.accent != accent;
}
