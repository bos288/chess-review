/// The moves in a horizontal strip, each with its label mark; the selected
/// move stays in view.
library;

import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
import '../theme/app_theme.dart';
import 'move_labels.dart';

class MoveStrip extends StatefulWidget {
  const MoveStrip({
    super.key,
    required this.sans,
    required this.labels,
    required this.current,
    required this.onSelect,
    this.whiteFirst = true,
    this.firstMoveNumber = 1,
  });

  final List<String> sans;

  /// Label of each move; null where not classified yet.
  final List<MoveLabel?> labels;

  /// Selected position: move `current - 1` is highlighted (none at 0).
  final int current;

  /// Called with the position after the tapped move.
  final ValueChanged<int> onSelect;
  final bool whiteFirst;
  final int firstMoveNumber;

  @override
  State<MoveStrip> createState() => _MoveStripState();
}

class _MoveStripState extends State<MoveStrip> {
  late List<GlobalKey> _keys = _makeKeys();

  List<GlobalKey> _makeKeys() =>
      List.generate(widget.sans.length, (_) => GlobalKey());

  @override
  void didUpdateWidget(MoveStrip old) {
    super.didUpdateWidget(old);
    if (old.sans.length != widget.sans.length) _keys = _makeKeys();
    if (old.current != widget.current) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  void _reveal() {
    final i = widget.current - 1;
    if (!mounted || i < 0 || i >= _keys.length) return;
    final ctx = _keys[i].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.5,
      duration: AppDurations.swap,
      curve: appCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      height: 44,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            for (var m = 0; m < widget.sans.length; m++) _move(m, text),
          ],
        ),
      ),
    );
  }

  Widget _move(int m, TextTheme text) {
    final white = (m % 2 == 0) == widget.whiteFirst;
    final label = widget.labels[m];
    final selected = widget.current == m + 1;
    final number =
        widget.firstMoveNumber + (widget.whiteFirst ? m ~/ 2 : (m + 1) ~/ 2);
    final prefix = white ? '$number.' : (m == 0 ? '$number...' : null);
    return Row(
      key: _keys[m],
      mainAxisSize: MainAxisSize.min,
      children: [
        if (prefix != null)
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 2),
            child: Text(
              prefix,
              style: text.bodySmall?.copyWith(
                color: AppColors.textMuted,
                fontFeatures: tabular,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => widget.onSelect(m + 1),
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: AppDurations.press,
                  curve: appCurve,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.raisedHigh : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (label != null && label.notable) ...[
                        LabelBadge(label, size: 14),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        widget.sans[m],
                        style: text.bodyMedium?.copyWith(
                          color: selected
                              ? AppColors.text
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // The orange position marker, as on the graph.
                Positioned(
                  left: 6,
                  right: 6,
                  bottom: 0,
                  child: AnimatedOpacity(
                    duration: AppDurations.press,
                    opacity: selected ? 1 : 0,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
