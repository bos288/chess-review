/// The top of a profile: the current rating in each time class (tapping one
/// filters the games), the rating's course over the games listed, and how
/// many were won, drawn and lost.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../chesscom/models.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/section_card.dart';
import '../widgets/skeleton.dart';

class RatingPanel extends StatelessWidget {
  const RatingPanel({
    super.key,
    required this.username,
    required this.games,
    required this.selected,
    required this.onSelect,
  });

  final String username;

  /// All recent games, newest first.
  final List<ChessComGame> games;

  /// The time class shown; null for all.
  final TimeClass? selected;
  final ValueChanged<TimeClass?> onSelect;

  Player _me(ChessComGame g) => g.playedWhite(username) ? g.white : g.black;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final byClass = <TimeClass, List<ChessComGame>>{};
    for (final g in games) {
      byClass.putIfAbsent(g.timeClass, () => []).add(g);
    }
    if (byClass.isEmpty) return const SizedBox.shrink();

    // Ratings of different time classes don't compare, so "All" draws the
    // one played most.
    final charted =
        selected ??
        byClass.keys.reduce(
          (a, b) => byClass[b]!.length > byClass[a]!.length ? b : a,
        );
    final ratings = [
      for (final g in (byClass[charted] ?? const []).reversed)
        if (_me(g).rating > 0) _me(g).rating,
    ];
    final change = ratings.length < 2 ? 0 : ratings.last - ratings.first;
    final shown = selected == null ? games : byClass[selected] ?? const [];
    int count(Outcome o) => shown.where((g) => _me(g).outcome == o).length;
    final won = count(Outcome.win);
    final drawn = count(Outcome.draw);
    final lost = count(Outcome.loss);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _ClassTab(
                  name: 'All',
                  figure: '${games.length}',
                  semantics: 'All, ${games.length} games',
                  selected: selected == null,
                  onTap: () => onSelect(null),
                ),
                for (final c in TimeClass.values)
                  if (byClass[c] case final list?)
                    _ClassTab(
                      name: timeClassName(c),
                      figure: '${_me(list.first).rating}',
                      semantics:
                          '${timeClassName(c)}, rated ${_me(list.first).rating}',
                      selected: selected == c,
                      onTap: () => onSelect(c),
                    ),
              ],
            ),
            const Divider(),
            if (ratings.length > 1) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${timeClassName(charted)} rating, '
                        'last ${ratings.length} games',
                        style: text.bodySmall,
                      ),
                    ),
                    Text(
                      change > 0
                          ? '+$change'
                          : change < 0
                          ? '−${-change}'
                          : '±0',
                      style: text.titleSmall?.copyWith(
                        fontFeatures: tabular,
                        color: change > 0
                            ? context.colors.positive
                            : change < 0
                            ? context.colors.negative
                            : context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                label:
                    '${timeClassName(charted)} rating from ${ratings.first} '
                    'to ${ratings.last}',
                child: ExcludeSemantics(
                  child: SizedBox(
                    height: 88,
                    child: CustomPaint(
                      painter: _RatingPainter(
                        ratings,
                        text.labelMedium!.copyWith(fontFeatures: tabular),
                        MediaQuery.textScalerOf(context),
                        context.colors,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  PartsBar(
                    parts: [
                      (won, context.colors.positive),
                      (drawn, context.colors.textMuted),
                      (lost, context.colors.negative),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final s in [
                        '$won won',
                        '$drawn drawn',
                        '$lost lost',
                      ])
                        Text(
                          s,
                          style: text.bodySmall?.copyWith(
                            fontFeatures: tabular,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [RatingPanel] while the games load.
class RatingPanelSkeleton extends StatelessWidget {
  const RatingPanelSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    // The tabs' padding and selection line.
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
                      child: Column(
                        children: [
                          Bone.text(text.labelMedium, width: 36),
                          const SizedBox(height: 4),
                          Bone.text(displayStyle(18), width: 48),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Bone.text(text.bodySmall, width: 150),
                  Bone.text(text.titleSmall, width: 28),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Bone(height: 72, radius: 8),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  const Bone(height: 6, radius: 3),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Bone.text(text.bodySmall, width: 44),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassTab extends StatelessWidget {
  const _ClassTab({
    required this.name,
    required this.figure,
    required this.semantics,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String figure;
  final String semantics;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: semantics,
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppDurations.press,
            curve: appCurve,
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
            decoration: BoxDecoration(
              color: selected ? context.colors.raised : context.colors.card,
              border: Border(
                bottom: BorderSide(
                  width: 2,
                  color: selected ? context.colors.accent : Colors.transparent,
                ),
              ),
            ),
            child: Column(
              children: [
                Text(
                  name,
                  maxLines: 1,
                  style: text.labelMedium?.copyWith(
                    color: selected ? context.colors.text : context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    figure,
                    style: displayStyle(
                      18,
                      color: selected
                          ? context.colors.text
                          : context.colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The rating after each game, oldest first, between its lowest and highest
/// values, which are written at the right.
class _RatingPainter extends CustomPainter {
  _RatingPainter(this.ratings, this.labels, this.scaler, this.colors);

  final AppColors colors;
  final List<int> ratings;
  final TextStyle labels;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final low = ratings.reduce(math.min), high = ratings.reduce(math.max);
    TextPainter label(int v) => TextPainter(
      text: TextSpan(text: '$v', style: labels),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final top = label(high), bottom = label(low);
    final right = size.width - 16 - math.max(top.width, bottom.width) - 12;
    const y0 = 8.0;
    final y1 = size.height - 8;
    double x(int i) => 16 + (right - 16) * i / (ratings.length - 1);
    double y(int v) =>
        high == low ? (y0 + y1) / 2 : y1 - (y1 - y0) * (v - low) / (high - low);

    final grid = Paint()..color = colors.hairline;
    for (final (v, t) in [(high, top), if (low != high) (low, bottom)]) {
      canvas.drawLine(Offset(16, y(v)), Offset(right, y(v)), grid);
      t.paint(
        canvas,
        Offset(size.width - 16 - t.width, y(v) - t.height / 2),
      );
    }
    final line = Path()..moveTo(x(0), y(ratings.first));
    for (var i = 1; i < ratings.length; i++) {
      line.lineTo(x(i), y(ratings[i]));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = colors.text
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    final now = Offset(x(ratings.length - 1), y(ratings.last));
    canvas.drawCircle(now, 6, Paint()..color = colors.card);
    canvas.drawCircle(now, 4, Paint()..color = colors.accent);
  }

  @override
  bool shouldRepaint(_RatingPainter old) =>
      old.colors != colors ||
      old.ratings != ratings || old.labels != labels || old.scaler != scaler;
}
