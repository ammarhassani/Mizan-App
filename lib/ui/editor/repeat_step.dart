import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../design/look.dart';
import '../day/plan.dart' show dateWords;
import 'item_editor.dart';

const weekdayCodes = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

/// How often (spec §6.1.3), then the start and end dates. An item being
/// edited keeps its start, unless it happens once: then its day moves.
List<Widget> repeatStep(
  BuildContext context,
  EditorDraft d,
  EditorScope s,
  VoidCallback changed, {
  required bool editing,
}) {
  final look = Look.of(context), t = look.t, l = context.l10n;
  final r = d.repeat;
  final others = s.others(d.id).where((x) => x.kind != ItemKind.axiom).toList();
  void set(RepeatRule x) {
    d.repeat = x;
    changed();
  }

  Widget label(String v) => look.text(v, t.secondary, color: look.muted);
  Widget day(int k) => look.wheel(
    key: ValueKey('day-${r.runtimeType}'),
    count: k == 31 ? 31 : 30,
    value: switch (r) {
      MonthlyGregorianRepeat(:final day) => day - 1,
      MonthlyHijriRepeat(:final days) => (days.toList()..sort()).first - 1,
      _ => 0,
    },
    label: (i) => l.dayOfMonth(context.n(i + 1)),
    onChanged: (i) => set(
      r is MonthlyHijriRepeat
          ? MonthlyHijriRepeat({i + 1})
          : MonthlyGregorianRepeat(i + 1),
    ),
    name: r is MonthlyHijriRepeat ? l.repeatHijri : l.repeatMonthly,
  );

  // A date named [name] on one wheel: two years of days from [base].
  Widget date(
    String name,
    CivilDate base,
    CivilDate v,
    ValueChanged<CivilDate> to,
  ) => look.wheel(
    key: ValueKey(name),
    count: 731,
    value: base.daysUntil(v).clamp(0, 730),
    label: (i) => dateWords(l, base.addDays(i), context.n),
    onChanged: (i) => to(base.addDays(i)),
    name: name,
  );

  final once = r is OnceRepeat;
  final first = d.startDate.compareTo(s.today) < 0 ? d.startDate : s.today;
  return [
    look.choices(
      [
        (0, l.repeatOnce),
        (1, l.repeatDaily),
        (2, l.repeatWeekdays),
        (3, l.repeatTimesPer),
        (4, l.repeatEveryN),
        (5, l.repeatMonthly),
        (6, l.repeatHijri),
        if (others.isNotEmpty || r is LinkedRepeat) (7, l.repeatLinked),
      ],
      (k) =>
          k ==
          switch (r) {
            OnceRepeat() => 0,
            DailyRepeat() => 1,
            WeekdaysRepeat() => 2,
            TimesPerRepeat() => 3,
            EveryNDaysRepeat() => 4,
            MonthlyGregorianRepeat() => 5,
            MonthlyHijriRepeat() => 6,
            LinkedRepeat() => 7,
          },
      (k) => set(switch (k) {
        0 => OnceRepeat(d.startDate),
        1 => const DailyRepeat(),
        2 => WeekdaysRepeat({d.startDate.weekday}),
        3 => const TimesPerRepeat(3, RepeatPeriod.week),
        4 => const EveryNDaysRepeat(2),
        5 => MonthlyGregorianRepeat(d.startDate.day),
        6 => MonthlyHijriRepeat({s.clock.hijriDaytime(d.startDate).day}),
        _ => LinkedRepeat(others[0].id),
      }),
    ),
    look.gap(3),
    ...switch (r) {
      WeekdaysRepeat(:final weekdays) => [
        Wrap(
          spacing: t.space(2),
          runSpacing: t.space(2),
          children: [
            for (var w = 1; w <= 7; w++)
              look.toggle(
                l.weekday(weekdayCodes[w - 1]),
                weekdays.contains(w),
                () {
                  final next = {...weekdays};
                  if (!next.remove(w)) next.add(w);
                  set(WeekdaysRepeat(next));
                },
              ),
          ],
        ),
      ],
      TimesPerRepeat(:final count, :final period) => [
        look.wheel(
          key: const ValueKey('timesPer'),
          count: period == RepeatPeriod.week ? 7 : 31,
          value: count - 1,
          label: (i) => l.timesCount(i + 1, context.n(i + 1)),
          onChanged: (i) => set(TimesPerRepeat(i + 1, period)),
          name: l.repeatTimesPer,
        ),
        look.gap(2),
        look.choices(
          [(RepeatPeriod.week, l.perWeek), (RepeatPeriod.month, l.perMonth)],
          (p) => p == period,
          (p) => set(
            TimesPerRepeat(p == RepeatPeriod.week && count > 7 ? 7 : count, p),
          ),
        ),
      ],
      EveryNDaysRepeat(:final n) => [
        look.wheel(
          key: const ValueKey('everyN'),
          count: 59,
          value: (n - 2).clamp(0, 58),
          label: (i) => l.everyNDays(i + 2, context.n(i + 2)),
          onChanged: (i) => set(EveryNDaysRepeat(i + 2)),
          name: l.repeatEveryN,
        ),
      ],
      MonthlyGregorianRepeat() => [day(31)],
      // ponytail: one Hijri day from here; several (the White Days) come
      // from presets and stay until the wheel is turned.
      MonthlyHijriRepeat(:final days) => [
        if (days.length > 1) ...[
          look.text(
            context.joinList([
              for (final x in days.toList()..sort()) l.dayOfMonth(context.n(x)),
            ]),
            t.body,
          ),
          look.gap(2),
        ],
        day(30),
      ],
      LinkedRepeat(:final itemId) => [
        label(l.whichItem),
        look.gap(2),
        look.choices(
          [for (final x in others) (x.id, x.name)],
          (id) => id == itemId,
          (id) => set(LinkedRepeat(id)),
        ),
      ],
      OnceRepeat() || DailyRepeat() => const <Widget>[],
    },
    if (!editing || once) ...[
      look.gap(5),
      label(once ? l.onDay : l.startsOn),
      look.gap(2),
      date(once ? l.onDay : l.startsOn, first, d.startDate, (v) {
        d.startDate = v;
        if (d.endDate case final e? when e.compareTo(v) < 0) d.endDate = v;
        changed();
      }),
    ],
    if (!once) ...[
      look.gap(5),
      look.choices(
        [(false, l.endNone), (true, l.endOn)],
        (v) => v == (d.endDate != null),
        (v) {
          d.endDate = v ? d.startDate.addDays(30) : null;
          changed();
        },
      ),
      if (d.endDate case final end?) ...[
        look.gap(2),
        date(l.endOn, d.startDate, end, (v) {
          d.endDate = v;
          changed();
        }),
      ],
    ],
  ];
}
