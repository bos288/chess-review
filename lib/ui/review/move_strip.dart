/// The moves in a horizontal strip, each with its label mark; the selected
/// move stays in view.
library;

import 'package:material_ui/material_ui.dart';

import '../../analysis/classifier.dart';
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
    Scrollable.ensureVisible(ctx,
        alignment: 0.5, duration: const Duration(milliseconds: 200));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return SizedBox(
      height: 44,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          for (var m = 0; m < widget.sans.length; m++)
            _move(context, m, scheme, text),
        ]),
      ),
    );
  }

  Widget _move(BuildContext context, int m, ColorScheme scheme, TextTheme text) {
    final white = (m % 2 == 0) == widget.whiteFirst;
    final label = widget.labels[m];
    final mark = label?.symbol ?? '';
    final selected = widget.current == m + 1;
    final number = widget.firstMoveNumber +
        (widget.whiteFirst ? m ~/ 2 : (m + 1) ~/ 2);
    final prefix = white ? '$number.' : (m == 0 ? '$number...' : null);
    return Padding(
      key: _keys[m],
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 6),
      child: Material(
        color: selected ? scheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => widget.onSelect(m + 1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(children: [
              if (prefix != null) ...[
                Text(prefix,
                    style: text.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
                const SizedBox(width: 3),
              ],
              Text(
                widget.sans[m],
                style: text.bodyMedium?.copyWith(
                  color: mark.isEmpty ? null : label!.color,
                  fontWeight: selected ? FontWeight.w700 : null,
                ),
              ),
              if (mark.isNotEmpty)
                Text(mark,
                    style: text.labelMedium?.copyWith(
                        color: label!.color, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      ),
    );
  }
}
