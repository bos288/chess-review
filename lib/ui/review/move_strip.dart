/// The moves in a horizontal strip, each with its label mark. The selected
/// move sits in the middle; scrolling the strip selects whichever move
/// passes the middle, so the board follows, as when dragging on the graph.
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

  /// The strip is moving because of the user's finger (or its fling), not
  /// because it is following the selection.
  bool _scrubbing = false;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  /// The move at the middle of the strip, or null before layout.
  int? _middleMove() {
    final strip = context.findRenderObject() as RenderBox?;
    if (strip == null || !strip.hasSize || _keys.isEmpty) return null;
    final middle = strip.size.width / 2;
    // Moves lie left to right: find the last one starting before the middle.
    var low = 0, high = _keys.length - 1;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      final box = _keys[mid].currentContext?.findRenderObject() as RenderBox?;
      if (box == null) return null;
      if (box.localToGlobal(Offset.zero, ancestor: strip).dx <= middle) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low;
  }

  bool _onScroll(ScrollNotification n) {
    if (n is ScrollStartNotification) {
      _scrubbing = n.dragDetails != null;
    } else if (n is ScrollUpdateNotification && _scrubbing) {
      final move = _middleMove();
      if (move != null && move + 1 != widget.current) {
        widget.onSelect(move + 1);
      }
    } else if (n is ScrollEndNotification && _scrubbing) {
      _scrubbing = false;
      // A finger that caught a fling may go on dragging: centre on release.
      if (!_touched) _centre();
    }
    return false;
  }

  void _centre() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());

  void _released() {
    _touched = false;
    if (!_scrubbing) _centre();
  }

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
    if (!mounted || _scrubbing || _touched) return;
    if (i < 0 || i >= _keys.length) return;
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
      child: Listener(
        onPointerDown: (_) => _touched = true,
        onPointerUp: (_) => _released(),
        onPointerCancel: (_) => _released(),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              // Room for the first and last moves to reach the middle.
              padding: EdgeInsets.symmetric(horizontal: c.maxWidth / 2),
              child: Row(
                children: [
                  for (var m = 0; m < widget.sans.length; m++) _move(m, text),
                ],
              ),
            ),
          ),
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
                color: context.colors.textMuted,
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
                    color: selected ? context.colors.raisedHigh : Colors.transparent,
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
                              ? context.colors.text
                              : context.colors.textSecondary,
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
                        color: context.colors.accent,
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
