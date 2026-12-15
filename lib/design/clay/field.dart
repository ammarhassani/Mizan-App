import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Words typed into a recess cut in the wall ([fill], outlined in [edge],
/// in [focus] while it has the keyboard), its [label] written above it in
/// [labelStyle]. Starts at [initial]; every change goes to [onChanged].
/// [number]: a number pad. One line; the label and the words are one field
/// to a screen reader.
class ClayField extends StatefulWidget {
  const ClayField({
    super.key,
    required this.label,
    required this.initial,
    required this.onChanged,
    required this.style,
    required this.labelStyle,
    required this.fill,
    required this.edge,
    required this.focus,
    this.radius = 3,
    this.number = false,
  });
  final String label, initial;
  final ValueChanged<String> onChanged;
  final TextStyle style, labelStyle;
  final Color fill, edge, focus;
  final double radius;
  final bool number;

  @override
  State<ClayField> createState() => _ClayFieldState();
}

class _ClayFieldState extends State<ClayField> {
  late final _text = TextEditingController(text: widget.initial);
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(w.label, style: w.labelStyle),
          const SizedBox(height: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _focus.requestFocus,
            child: ListenableBuilder(
              listenable: _focus,
              builder: (_, child) => DecoratedBox(
                decoration: BoxDecoration(
                  color: w.fill,
                  border: Border.all(
                    color: _focus.hasFocus ? w.focus : w.edge,
                    width: _focus.hasFocus ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(w.radius),
                ),
                child: child,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: EditableText(
                    controller: _text,
                    focusNode: _focus,
                    style: w.style,
                    cursorColor: w.style.color ?? w.edge,
                    backgroundCursorColor: w.fill,
                    selectionColor: w.focus.withValues(alpha: 0.35),
                    keyboardType: w.number
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : TextInputType.text,
                    inputFormatters: [
                      FilteringTextInputFormatter.singleLineFormatter,
                    ],
                    textInputAction: TextInputAction.done,
                    onChanged: w.onChanged,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
