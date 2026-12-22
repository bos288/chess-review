/// The evaluation graph: White's share of the game over time, with dots
/// for notable moves and the orange position marker. Tap or drag to jump.
library;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class EvalGraph extends StatelessWidget {
  const EvalGraph({
    super.key,
    required this.whiteWins,
    required this.markers,
    required this.current,
    required this.onSelect,
    this.height = 64,
    this.radius = 8,
  });

  /// White's expected points at each position; null where not evaluated.
  final List<double?> whiteWins;

  /// Dot colour by position index (the position after a notable move).
  final Map<int, Color> markers;
  final int current;
  final ValueChanged<int> onSelect;
  final double height;

  /// Corner radius; 0 where the graph is part of a larger shape.
  final double radius;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              // The marker glides to the selected position.
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: current.toDouble()),
                duration: AppDurations.swap,
                curve: appCurve,
                builder: (context, cursor, _) => CustomPaint(
                  // White's side would run into a light page.
                  foregroundPainter: radius == 0
                      ? null
                      : _OutlinePainter(radius, context.colors.hairline),
                  size: Size(width, height),
                  painter: _GraphPainter(
                    whiteWins,
                    markers,
                    cursor,
                    context.colors,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.wins, this.markers, this.cursor, this.colors);

  final AppColors colors;
  final List<double?> wins;
  final Map<int, Color> markers;
  final double cursor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.evalDark);
    final n = wins.length;
    if (n == 0) return;
    double x(num i) => n == 1 ? 0 : w * i / (n - 1);

    // Unevaluated positions repeat the last known value; a little headroom
    // keeps decided games off the very edge.
    var last = 0.5;
    double y(double win) => 2 + (h - 4) * (1 - win);
    final points = [
      for (var i = 0; i < n; i++) Offset(x(i), y(last = wins[i] ?? last)),
    ];
    final area = Path()..moveTo(0, h);
    for (final p in points) {
      area.lineTo(p.dx, p.dy);
    }
    area
      ..lineTo(points.last.dx, h)
      ..close();
    canvas.drawPath(area, Paint()..color = colors.evalLight);
    canvas.drawLine(
      Offset(0, h / 2),
      Offset(w, h / 2),
      Paint()..color = const Color(0x40808080),
    );

    final cx = x(cursor.clamp(0, n - 1));
    canvas.drawLine(
      Offset(cx, 0),
      Offset(cx, h),
      Paint()
        ..color = colors.accent
        ..strokeWidth = 2,
    );
    for (final e in markers.entries) {
      if (e.key < 0 || e.key >= n) continue;
      canvas.drawCircle(points[e.key], 4.5, Paint()..color = colors.page);
      canvas.drawCircle(points[e.key], 3.5, Paint()..color = e.value);
    }
  }

  @override
  bool shouldRepaint(_GraphPainter old) =>
      old.colors != colors ||
      old.wins != wins || old.markers != markers || old.cursor != cursor;
}

class _OutlinePainter extends CustomPainter {
  _OutlinePainter(this.radius, this.color);

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      Radius.circular(radius),
    ),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke,
  );

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.radius != radius || old.color != color;
}
