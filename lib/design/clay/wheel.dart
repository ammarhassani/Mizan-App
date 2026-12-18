import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The values off a wheel's middle, faded to at least 3:1 on the wall in
/// both themes (3.2:1 by day, 4.9:1 at night).
const kWheelOffOpacity = .55;

/// A wheel of [count] values, [label] naming each, the chosen one resting in
/// a recess ([recess], outlined in [edge]) across its middle. Turned by a
/// drag or a flick; the arrow keys step it. To a screen reader it is one
/// adjustable value named [name]. A [value] set from outside turns it.
class ClayWheel extends StatefulWidget {
  const ClayWheel({
    super.key,
    required this.count,
    required this.value,
    required this.label,
    required this.onChanged,
    required this.name,
    required this.style,
    required this.recess,
    required this.edge,
    this.radius = 3,
  });
  final int count, value;
  final String Function(int) label;
  final ValueChanged<int> onChanged;
  final String name;
  final TextStyle style;
  final Color recess, edge;
  final double radius;

  @override
  State<ClayWheel> createState() => _ClayWheelState();
}

class _ClayWheelState extends State<ClayWheel> {
  late final _wheel = FixedExtentScrollController(
    initialItem: widget.value.clamp(0, widget.count - 1),
  );

  /// The last value this wheel gave or was turned to: any other comes from
  /// outside.
  late var _known = widget.value;

  @override
  void didUpdateWidget(ClayWheel old) {
    super.didUpdateWidget(old);
    if (widget.value == _known) return;
    _known = widget.value;
    // After this frame: turning reports the value, which rebuilds the parent.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _wheel.hasClients) _wheel.jumpToItem(_known);
    });
  }

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  void _turn(int i) {
    if (i >= 0 && i < widget.count) _wheel.jumpToItem(i);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget, v = w.value;
    final extent =
        MediaQuery.textScalerOf(context).scale(w.style.fontSize ?? 18) *
            (w.style.height ?? 1.4) +
        16;
    return Semantics(
      container: true,
      label: w.name,
      value: w.label(v),
      increasedValue: v + 1 < w.count ? w.label(v + 1) : null,
      decreasedValue: v > 0 ? w.label(v - 1) : null,
      onIncrease: v + 1 < w.count ? () => _turn(v + 1) : null,
      onDecrease: v > 0 ? () => _turn(v - 1) : null,
      child: Focus(
        onKeyEvent: (_, e) {
          if (e is KeyUpEvent) return KeyEventResult.ignored;
          final k = e.logicalKey;
          if (k == LogicalKeyboardKey.arrowDown) {
            _turn(v + 1);
          } else if (k == LogicalKeyboardKey.arrowUp) {
            _turn(v - 1);
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        child: ExcludeSemantics(
          child: SizedBox(
            height: extent * 3,
            child: Stack(
              alignment: AlignmentDirectional.center,
              children: [
                SizedBox(
                  height: extent,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: w.recess,
                      border: Border.all(color: w.edge),
                      borderRadius: BorderRadius.circular(w.radius),
                    ),
                  ),
                ),
                ListWheelScrollView.useDelegate(
                  controller: _wheel,
                  itemExtent: extent,
                  physics: const FixedExtentScrollPhysics(),
                  diameterRatio: 3,
                  overAndUnderCenterOpacity: kWheelOffOpacity,
                  onSelectedItemChanged: (i) {
                    _known = i;
                    w.onChanged(i);
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: w.count,
                    builder: (_, i) => Center(
                      child: Text(w.label(i), style: w.style, maxLines: 1),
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

/// A clock time on two wheels, hours then minutes, read left to right in
/// either language, as times are written. [digits] writes each number.
class ClockWheels extends StatelessWidget {
  const ClockWheels({
    super.key,
    required this.hour,
    required this.minute,
    required this.onChanged,
    required this.hourName,
    required this.minuteName,
    required this.digits,
    required this.style,
    required this.recess,
    required this.edge,
    this.radius = 3,
  });
  final int hour, minute;
  final void Function(int hour, int minute) onChanged;
  final String hourName, minuteName;
  final String Function(String) digits;
  final TextStyle style;
  final Color recess, edge;
  final double radius;

  @override
  Widget build(BuildContext context) {
    String two(int i) => digits(i.toString().padLeft(2, '0'));
    Widget wheel(int count, int value, String name, ValueChanged<int> to) =>
        Expanded(
          child: ClayWheel(
            count: count,
            value: value,
            label: two,
            onChanged: to,
            name: name,
            style: style,
            recess: recess,
            edge: edge,
            radius: radius,
          ),
        );
    // Screen readers too take the hour first, in Arabic as well.
    return Semantics(
      container: true,
      textDirection: TextDirection.ltr,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          wheel(24, hour, hourName, (h) => onChanged(h, minute)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ExcludeSemantics(child: Text(':', style: style)),
          ),
          wheel(60, minute, minuteName, (m) => onChanged(hour, m)),
        ],
      ),
    );
  }
}
