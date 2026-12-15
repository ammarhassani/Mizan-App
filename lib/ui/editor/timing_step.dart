import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/l10n_ext.dart';
import '../../design/look.dart';
import 'item_editor.dart';

/// "Does this have a time?" (spec §6.1.2).
List<Widget> hasTimeStep(
  BuildContext context,
  EditorDraft d,
  EditorScope s,
  VoidCallback changed,
) {
  final l = context.l10n;
  return [
    Look.of(context).choices(
      [(true, l.hasTimeYes), (false, l.hasTimeNo)],
      (v) => v == d.timed,
      (v) {
        d.setTimed(v, s.kept);
        changed();
      },
      keyOf: hasTimeKey,
    ),
  ];
}

/// No time: the period it is due in. A time: each of the day's times, at
/// a time, between two, or after an event; another may be added. Anytime
/// is always the only timing, so it offers none.
List<Widget> timingStep(
  BuildContext context,
  EditorDraft d,
  EditorScope s,
  VoidCallback changed,
) {
  final look = Look.of(context), t = look.t, l = context.l10n;
  if (!d.timed) {
    return [
      look.choices(
        [
          (AnytimePeriod.day, l.periodDay),
          (AnytimePeriod.week, l.periodWeek),
          (AnytimePeriod.month, l.periodMonth),
        ],
        (p) => p == d.period,
        (p) {
          d.period = p;
          changed();
        },
      ),
    ];
  }
  final hit = dislikedAt(buildItem(d), s.clock, s.today);
  final many = d.timings.length > 1;
  return [
    for (final (i, _) in d.timings.indexed) ...[
      if (many) ...[
        if (i > 0) look.gap(6),
        look.text(
          l.timingNumber(context.n(i + 1)),
          t.body,
          weight: FontWeight.w600,
        ),
        look.gap(2),
      ],
      ..._timing(context, d, s, i, changed),
      if (hit?.index == i) ...dislikedNote(context, d, hit!, changed),
      if (many)
        look.link(l.removeTiming, () {
          d.timings.removeAt(i);
          changed();
        }),
    ],
    look.gap(4),
    look.link(l.addTiming, () {
      d.timings.add(d.newTiming(s.kept));
      changed();
    }, key: addTimingKey),
  ];
}

/// The note for a worship habit timed in a disliked time, and the nearest
/// allowed time to take instead. Never blocks saving.
List<Widget> dislikedNote(
  BuildContext context,
  EditorDraft d,
  ({int index, tz.TZDateTime nearest}) hit,
  VoidCallback changed,
) {
  final look = Look.of(context), l = context.l10n;
  final at = ClockRef(hit.nearest.hour, hit.nearest.minute);
  return [
    look.gap(3),
    look.text(l.dislikedNote, look.t.body),
    look.link(l.useTimeInstead(context.hm(hit.nearest)), () {
      d.timings[hit.index] = switch (d.timings[hit.index]) {
        FixedTiming(:final duration) => FixedTiming(at, duration: duration),
        WindowTiming(:final end) => WindowTiming(at, end),
        final other => other,
      };
      changed();
    }),
  ];
}

/// Time [i]: its mode, then what that mode asks.
List<Widget> _timing(
  BuildContext context,
  EditorDraft d,
  EditorScope s,
  int i,
  VoidCallback changed,
) {
  final look = Look.of(context), t = look.t, l = context.l10n;
  final timing = d.timings[i];
  void set(Timing x) {
    d.timings[i] = x;
    changed();
  }

  // Where a new mode starts from: this time's start, kept.
  final from = switch (timing) {
    FixedTiming(:final at) => at,
    WindowTiming(:final start) => start,
    _ => d.newRef,
  };
  Widget label(String s) => look.text(s, t.secondary, color: look.muted);
  return [
    look.choices(
      [(0, l.modeFixed), (1, l.modeWindow), (2, l.modeAfter)],
      (m) =>
          m ==
          switch (timing) {
            FixedTiming() => 0,
            WindowTiming() => 1,
            _ => 2,
          },
      (m) => set(switch (m) {
        0 => FixedTiming(from),
        1 => WindowTiming(from, _later(from)),
        _ => AfterEventTiming(anchorChoices(context, d, s, after: true)[0].$1),
      }),
    ),
    look.gap(3),
    ...switch (timing) {
      FixedTiming(:final at, :final duration) => [
        ...timeRefPicker(
          context,
          d,
          s,
          at,
          (r) => set(FixedTiming(r, duration: duration)),
          slot: '$i-at',
        ),
        look.gap(3),
        look.wheel(
          key: ValueKey('$i-duration'),
          count: 97,
          value: ((duration?.inMinutes ?? 0) ~/ 5).clamp(0, 96),
          label: (k) =>
              k == 0 ? l.durationNone : l.minutesLong(k * 5, context.n(k * 5)),
          onChanged: (k) => set(
            FixedTiming(at, duration: k == 0 ? null : Duration(minutes: k * 5)),
          ),
          name: l.durationName,
        ),
      ],
      WindowTiming(:final start, :final end) => [
        label(l.windowFrom),
        ...timeRefPicker(
          context,
          d,
          s,
          start,
          (r) => set(WindowTiming(r, end)),
          slot: '$i-start',
        ),
        look.gap(3),
        label(l.windowUntil),
        ...timeRefPicker(
          context,
          d,
          s,
          end,
          (r) => set(WindowTiming(start, r)),
          slot: '$i-end',
        ),
      ],
      AfterEventTiming(:final anchor, :final offset, :final deadline) => [
        look.choices(
          anchorChoices(context, d, s, after: true, current: anchor),
          (a) => a == anchor,
          (a) => set(AfterEventTiming(a, offset: offset, deadline: deadline)),
        ),
        look.gap(3),
        if (deadline == null)
          look.link(
            l.endTimeAdd,
            () => set(
              AfterEventTiming(anchor, offset: offset, deadline: d.newRef),
            ),
          )
        else ...[
          label(l.endTimeLabel),
          ...timeRefPicker(
            context,
            d,
            s,
            deadline,
            (r) => set(AfterEventTiming(anchor, offset: offset, deadline: r)),
            slot: '$i-deadline',
          ),
          look.link(
            l.endTimeNone,
            () => set(AfterEventTiming(anchor, offset: offset)),
          ),
        ],
      ],
      AnytimeTiming() => const <Widget>[],
    },
  ];
}

/// An hour after [r].
TimeRef _later(TimeRef r) => switch (r) {
  ClockRef(:final hour, :final minute) => ClockRef((hour + 1) % 24, minute),
  AnchorOffsetRef(:final anchor, :final offset) => AnchorOffsetRef(
    anchor,
    offset + const Duration(hours: 1),
  ),
};

/// One time: a clock time on two wheels, or an event and how long before
/// or after it (five-minute steps, three hours either way). [slot] keys
/// its wheels, so a wheel never takes over another's place.
List<Widget> timeRefPicker(
  BuildContext context,
  EditorDraft d,
  EditorScope s,
  TimeRef r,
  ValueChanged<TimeRef> set, {
  required String slot,
}) {
  final look = Look.of(context), l = context.l10n;
  final anchors = anchorChoices(context, d, s);
  return [
    if (d.clockAllowed) ...[
      look.choices(
        [(true, l.refClock), (false, l.refEvent)],
        (v) => v == (r is ClockRef),
        (v) => set(
          v
              ? const ClockRef(9, 0)
              : AnchorOffsetRef(anchors[0].$1, Duration.zero),
        ),
      ),
      look.gap(2),
    ],
    switch (r) {
      ClockRef(:final hour, :final minute) => look.clock(
        hour,
        minute,
        (h, m) => set(ClockRef(h, m)),
        key: ValueKey('$slot-clock'),
        hourName: l.hourName,
        minuteName: l.minuteName,
        digits: context.n,
      ),
      AnchorOffsetRef(:final anchor, :final offset) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          look.choices(
            anchors,
            (a) => a == anchor,
            (a) => set(AnchorOffsetRef(a, offset)),
          ),
          look.gap(2),
          look.wheel(
            key: ValueKey('$slot-offset'),
            count: 73,
            value: ((offset.inMinutes + 180) / 5).round().clamp(0, 72),
            label: (k) => _offset(context, k * 5 - 180),
            onChanged: (k) =>
                set(AnchorOffsetRef(anchor, Duration(minutes: k * 5 - 180))),
            name: l.offsetName,
          ),
        ],
      ),
    },
  ];
}

String _offset(BuildContext context, int m) {
  final l = context.l10n, a = m.abs();
  return m == 0
      ? l.offsetNone
      : m < 0
      ? l.offsetBefore(a, context.n(a))
      : l.offsetAfter(a, context.n(a));
}

/// What a time can be set around, in the day's order: each prayer's start
/// and end, sunrise after Fajr, each commitment's start and end. With
/// [after], worded "After …", with other items' completion too, and for a
/// habit only the prayers the user keeps (spec §6.7: anchoring to an
/// unkept prayer is fragile), plus [current].
List<(AnchorRef, String)> anchorChoices(
  BuildContext context,
  EditorDraft d,
  EditorScope s, {
  bool after = false,
  AnchorRef? current,
}) {
  final l = context.l10n;
  String w(String noun) => after ? l.afterAnchor(noun) : noun;
  bool offered(AnchorRef a, PrayerId p) =>
      !after || d.kind != ItemKind.habit || s.kept.contains(p) || a == current;
  final others = s.others(d.id);
  return [
    for (final p in PrayerId.values) ...[
      if (PrayerStartAnchor(p) case final a when offered(a, p))
        (a, w(context.prayerName(p))),
      if (PrayerEndAnchor(p) case final a when offered(a, p))
        (a, w(l.anchorPrayerEnds(context.prayerName(p)))),
      if (p == PrayerId.fajr)
        (const SunriseAnchor(), after ? l.afterSunrise : l.sunrise),
    ],
    for (final x in others)
      if (x.kind == ItemKind.axiom) ...[
        (AxiomStartAnchor(x.id), w(l.anchorStarts(x.name))),
        (AxiomEndAnchor(x.id), w(l.anchorEnds(x.name))),
      ],
    if (after)
      for (final x in others)
        if (x.kind != ItemKind.axiom)
          (ItemDoneAnchor(x.id), w(l.anchorDone(x.name))),
  ];
}
