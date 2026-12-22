/// A titled group of rows on one card (Settings, About).
library;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.children});

  final String title;

  /// Rows, separated by hairlines.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(title, style: displayStyle(16)),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0) const Divider(),
                child,
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// Parts of a whole as one thin bar, with a small gap between them; what the
/// parts don't fill shows as the empty track.
class PartsBar extends StatelessWidget {
  const PartsBar({super.key, required this.parts, this.total});

  final List<(num, Color)> parts;

  /// Defaults to the sum of [parts].
  final num? total;

  @override
  Widget build(BuildContext context) {
    final sum = parts.fold<num>(0, (a, p) => a + p.$1);
    final rest = (total ?? sum) - sum;
    int flex(num v) => (v / (sum + (rest > 0 ? rest : 0)) * 1000).ceil();
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          height: 6,
          child: Row(
            spacing: 2,
            children: [
              for (final (v, colour) in parts)
                if (v > 0)
                  Expanded(
                    flex: flex(v),
                    child: ColoredBox(
                      color: colour,
                      child: const SizedBox.expand(),
                    ),
                  ),
              if (rest > 0 || sum == 0)
                Expanded(
                  flex: sum == 0 ? 1 : flex(rest),
                  child: ColoredBox(
                    color: context.colors.raisedHigh,
                    child: SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
