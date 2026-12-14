import 'package:flutter/widgets.dart';

/// Anything that takes a tap: a button to screen readers, Enter or Space
/// from a keyboard with a ring in [focus] to show where it is, and [builder]
/// told while a finger is down. No ripple.
class Tap extends StatefulWidget {
  const Tap({
    super.key,
    required this.onTap,
    required this.focus,
    required this.builder,
    this.radius = 4,
    this.selected,
  });
  final VoidCallback onTap;
  final Color focus;
  final double radius;

  /// For a choice: whether it is the one chosen (told to screen readers).
  final bool? selected;
  final Widget Function(BuildContext context, bool pressed) builder;

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  var _down = false, _ring = false;

  void _press(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: widget.selected,
    inMutuallyExclusiveGroup: widget.selected != null,
    child: FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (v) => setState(() => _ring = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => widget.onTap(),
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: _ring ? Border.all(color: widget.focus, width: 2) : null,
            borderRadius: BorderRadius.circular(widget.radius + 2),
          ),
          child: widget.builder(context, _down),
        ),
      ),
    ),
  );
}

/// A carved slab: a block of plaster standing proud of the wall, its lower
/// lip showing, its outline in [edge]. Pressed, it sinks: the lip closes and
/// the face darkens to [pressedFill]. A [sunk] slab stays that way: the
/// chosen one of a carved choice.
class Slab extends StatelessWidget {
  const Slab({
    super.key,
    required this.onTap,
    required this.child,
    required this.fill,
    required this.pressedFill,
    required this.edge,
    required this.focus,
    this.radius = 3,
    this.minHeight = 52,
    this.padding = const EdgeInsetsDirectional.symmetric(
      horizontal: 16,
      vertical: 10,
    ),
    this.sunk,
  });
  final VoidCallback onTap;
  final Widget child;
  final Color fill, pressedFill, edge, focus;
  final double radius, minHeight;
  final EdgeInsetsGeometry padding;

  /// Null for an action; true or false for a choice, chosen or not.
  final bool? sunk;

  static const _lip = 3.0, _side = 1.5;

  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    focus: focus,
    radius: radius,
    selected: sunk,
    builder: (context, pressed) {
      final down = pressed || (sunk ?? false);
      final lip = down ? _side : _lip;
      // The slab sinks by what its lip loses: its height never changes.
      return Padding(
        padding: EdgeInsetsDirectional.only(top: _lip - lip),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: edge,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(_side, _side, _side, lip),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: down ? pressedFill : fill,
                borderRadius: BorderRadius.circular(radius - 1),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: minHeight - _lip - _side * 2,
                ),
                child: Padding(
                  padding: padding,
                  child: Center(widthFactor: 1, heightFactor: 1, child: child),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// [slabs] side by side, equal in width and height.
Widget even(List<Widget> slabs, Widget gap) => IntrinsicHeight(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, w) in slabs.indexed) ...[
        if (i > 0) gap,
        Expanded(child: w),
      ],
    ],
  ),
);
