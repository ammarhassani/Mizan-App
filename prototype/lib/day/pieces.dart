import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../cards/card_shell.dart';
import '../strings.dart';
import '../tokens.dart';

/// The day view's pieces, each laid out the same way: a time gutter, the
/// axis lane, then content. The timeline positions them.

/// A clock time in the gutter; tabular digits so the column lines up.
Widget dayTime(Look look, DateTime x, {bool strong = false, Color? color}) =>
    Text(
      look.s.hm(x),
      style: look
          .style(
            look.t.label,
            '',
            weight: strong ? FontWeight.w600 : FontWeight.w400,
            color: color ?? look.muted,
          )
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );

/// A rule across the day: a prayer (the spine) or a quiet marker such as
/// sunrise or midnight. Its label sits on the surface and cuts the line.
class DayRule extends StatelessWidget {
  const DayRule({
    super.key,
    required this.look,
    required this.at,
    required this.gutter,
    required this.lane,
    this.prayer,
    this.text,
    this.note,
    this.neutral = false,
  });
  final Look look;
  final DateTime at;
  final double gutter, lane;
  final PrayerId? prayer;

  /// A prayer on an excused day: time and hairline only, no name or note.
  final bool neutral;

  /// A quiet rule's words; a prayer's [note] is the break it cuts.
  final String? text, note;

  @override
  Widget build(BuildContext context) {
    final t = look.t;
    final p = neutral ? null : prayer;
    final label = p != null
        ? _prayer(p)
        : text == null
        ? null
        : look.text(text!, t.label, color: look.muted);
    return Row(
      children: [
        SizedBox(
          width: gutter,
          child: dayTime(
            look,
            at,
            strong: p != null,
            color: p == null ? null : look.ink,
          ),
        ),
        Expanded(
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              Container(
                height: p == null ? 1 : 2,
                color: p == null
                    ? look.muted.withValues(alpha: .35)
                    : look.accent(MizanKind.prayer),
              ),
              if (label != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: lane / 2 + t.space(3),
                  ),
                  child: ColoredBox(
                    color: look.sky.surface,
                    child: Padding(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: t.space(2),
                      ),
                      child: label,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Arabic first whatever the language, as on the prayer card; then the
  /// English name, then the break it cuts.
  Widget _prayer(PrayerId p) {
    final t = look.t, s = look.s;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        look.text(
          const S(Lang.ar).prayer(p),
          t.title,
          weight: FontWeight.w600,
          color: look.accent(MizanKind.prayer),
        ),
        if (!s.ar) ...[
          look.gap(2),
          look.text(s.prayer(p), t.label, weight: FontWeight.w600),
        ],
        if (note case final note?) ...[
          look.gap(3),
          Flexible(
            child: Text(
              note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: look.style(t.label, note, color: look.muted),
            ),
          ),
        ],
      ],
    );
  }
}

/// One thing at its time: kind mark, name and, quieter, its end.
class DayRow extends StatelessWidget {
  const DayRow({
    super.key,
    required this.look,
    required this.at,
    required this.kind,
    required this.name,
    required this.gutter,
    required this.indent,
    required this.onTap,
    this.showTime = true,
    this.trailing,
    this.done = false,
  });
  final Look look;
  final DateTime at;
  final MizanKind kind;
  final String name;

  /// Gutter width, then the space before the mark (axis and span lanes).
  final double gutter, indent;
  final VoidCallback onTap;
  final bool showTime, done;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final t = look.t;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(t.radiusSmall),
      child: Row(
        children: [
          SizedBox(width: gutter, child: showTime ? dayTime(look, at) : null),
          SizedBox(width: indent),
          Mark(kind.shape, done ? look.muted : look.accent(kind), size: 16),
          look.gap(3),
          // One line, name then its end: never overflows.
          Expanded(
            child: Text.rich(
              TextSpan(
                text: name,
                style: look.style(
                  t.body,
                  name,
                  color: done ? look.muted : look.ink,
                ),
                children: [
                  if (trailing case final tr?)
                    TextSpan(
                      text: '  $tr',
                      style: look.style(t.label, tr, color: look.muted),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (done)
            Icon(Icons.check_circle_rounded, size: 18, color: look.muted),
          look.gap(3),
        ],
      ),
    );
  }
}

/// Now: a line across the day, its time in the gutter.
class NowLine extends StatelessWidget {
  const NowLine({
    super.key,
    required this.look,
    required this.now,
    required this.gutter,
    required this.lane,
  });
  final Look look;
  final DateTime now;
  final double gutter, lane;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Semantics(
      label: look.s.now,
      child: Row(
        children: [
          SizedBox(
            width: gutter,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: look.ink,
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: look.t.space(2) - 2,
                    vertical: 1,
                  ),
                  child: dayTime(
                    look,
                    now,
                    strong: true,
                    color: look.sky.surface,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: lane,
            child: Center(
              child: SizedBox.square(
                dimension: 9,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: look.ink,
                    shape: const CircleBorder(),
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: Container(height: 1.5, color: look.ink)),
        ],
      ),
    ),
  );
}
