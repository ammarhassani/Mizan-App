import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../design/look.dart';
import '../../l10n/digits.dart';
import '../day/plan.dart' show dateWords;
import 'item_editor.dart';
import 'timing_step.dart' show dislikedNote;

/// The kind's own fields (spec §6.6, §6.7, §6.12), then the commitments it
/// may come up during (§6.5). Intake: how it is counted, Critical and the
/// lock screen. Habit: a preset's floor, or a custom one's class and size;
/// a worship habit's night wird. Task: notes, place, deadline, reminder.
List<Widget> kindFields(
  BuildContext context,
  EditorDraft d,
  EditorScope s,
  VoidCallback changed,
) {
  final look = Look.of(context), t = look.t, l = context.l10n;
  Widget label(String v) => look.text(v, t.secondary, color: look.muted);
  List<Widget> section(String title, List<Widget> body) => [
    look.gap(5),
    label(title),
    look.gap(2),
    ...body,
  ];
  final preset = s.presets.habits.where((p) => p.id == d.presetId).firstOrNull;
  final axioms = [
    for (final x in s.others(d.id))
      if (x.kind == ItemKind.axiom) x,
  ];
  final hit = dislikedAt(buildItem(d), s.clock, s.today);
  return [
    ...switch (d.kind) {
      ItemKind.intake => [
        ..._amount(context, d, changed),
        look.gap(5),
        look.toggle(l.critical, d.critical, () {
          d.critical = !d.critical;
          changed();
        }),
        look.gap(1),
        label(l.criticalHint),
        if (d.critical) ...[
          look.gap(3),
          look.toggle(l.lockScreenName, d.showNameOnLockScreen, () {
            d.showNameOnLockScreen = !d.showNameOnLockScreen;
            changed();
          }),
        ],
      ],
      ItemKind.habit when preset != null && preset.floors.isNotEmpty => section(
        l.floorTitle,
        [
          look.choices(
            [
              for (final f in preset.floors)
                (f, '${context.qty(f)} ${l.unitName(f, preset.unit)}'),
            ],
            (f) => f == d.floor,
            (f) {
              d.setFloor(s.presets, f);
              changed();
            },
          ),
        ],
      ),
      ItemKind.habit => [
        label(l.habitClassTitle),
        look.gap(2),
        look.choices(
          [
            (HabitClass.worshipVoluntary, l.classWorship),
            (HabitClass.life, l.classLife),
          ],
          (c) => c == d.habitClass,
          (c) {
            d.habitClass = c;
            changed();
          },
        ),
        ..._amount(context, d, changed, floor: true),
      ],
      ItemKind.task => [
        look.field(
          l.notesLabel,
          d.notes,
          (v) => d.notes = v,
          key: const ValueKey('notes'),
        ),
        look.gap(3),
        look.field(
          l.placeLabel,
          d.location,
          (v) => d.location = v,
          key: const ValueKey('place'),
        ),
        look.gap(5),
        look.choices(
          [(false, l.deadlineNone), (true, l.deadlineOn)],
          (v) => v == (d.deadline != null),
          (v) {
            d.deadline = v ? s.today.addDays(7) : null;
            changed();
          },
        ),
        if (d.deadline case final due?) ...[
          look.gap(2),
          look.wheel(
            key: const ValueKey('deadline'),
            count: 731,
            value: s.today.daysUntil(due).clamp(0, 730),
            label: (i) => dateWords(l, s.today.addDays(i), context.n),
            onChanged: (i) {
              d.deadline = s.today.addDays(i);
              changed();
            },
            name: l.deadlineOn,
          ),
        ],
        if (d.timed)
          ...section(l.reminderTitle, [
            look.choices(
              [
                (0, l.reminderNone),
                for (final m in [15, 30]) (m, l.offsetBefore(m, context.n(m))),
                for (final h in [1, 2])
                  (h * 60, l.hoursBefore(h, context.n(h))),
                (24 * 60, l.dayBefore),
              ],
              (m) => m == (d.reminderLead?.inMinutes ?? 0),
              (m) {
                d.reminderLead = m == 0 ? null : Duration(minutes: m);
                changed();
              },
            ),
          ]),
      ],
      ItemKind.axiom => const <Widget>[],
    },
    if (d.kind == ItemKind.habit &&
        d.habitClass == HabitClass.worshipVoluntary) ...[
      look.gap(5),
      look.toggle(l.nightWird, d.night, () {
        d.night = !d.night;
        changed();
      }),
      look.gap(1),
      label(l.nightWirdHint),
    ],
    if (hit != null) ...dislikedNote(context, d, hit, changed),
    if (axioms.isNotEmpty)
      ...section(l.allowedDuringTitle, [
        Wrap(
          spacing: t.space(2),
          runSpacing: t.space(2),
          children: [
            for (final a in axioms)
              look.toggle(a.name, d.allowedDuring.contains(a.id), () {
                if (!d.allowedDuring.remove(a.id)) d.allowedDuring.add(a.id);
                changed();
              }),
          ],
        ),
      ]),
  ];
}

/// How it is counted: a tick, a count or an amount; then its unit (a
/// preset's is fixed), and a day's target, or for a habit the size to
/// start with ([floor]); intake also takes quick adds.
List<Widget> _amount(
  BuildContext context,
  EditorDraft d,
  VoidCallback changed, {
  bool floor = false,
}) {
  final look = Look.of(context), t = look.t, l = context.l10n;
  // Typed in either digits, with either comma.
  double? number(String v) =>
      double.tryParse(formatDigits(v.trim(), arabic: false));
  final unit = d.unit;
  return [
    look.gap(5),
    look.choices(
      [
        (AmountType.tick, l.amountTick),
        (AmountType.count, l.amountCount),
        (AmountType.measure, l.amountMeasure),
      ],
      (a) => a == d.amountType,
      (a) {
        d.amountType = a;
        changed();
      },
    ),
    if (d.amountType != AmountType.tick) ...[
      look.gap(3),
      if (d.presetId != null && unit != null)
        look.text(l.unitIs(l.unitName(2, unit)), t.body)
      else
        look.field(
          l.unitLabel,
          unit ?? '',
          (v) => d.unit = v,
          key: const ValueKey('unit'),
        ),
      look.gap(3),
      look.field(
        floor ? l.floorTitle : l.targetLabel,
        d.target == null ? '' : context.qty(d.target!),
        (v) => d.target = number(v),
        key: const ValueKey('target'),
        number: true,
      ),
      if (!floor) ...[
        look.gap(3),
        look.field(
          l.quickAddsLabel,
          context.joinList([for (final q in d.quickAdds) context.qty(q)]),
          (v) => d.quickAdds = [
            for (final p in v.split(RegExp(r'[,،\s]+')))
              if (number(p) case final n? when n > 0) n,
          ],
          key: const ValueKey('quickAdds'),
          number: true,
        ),
      ],
    ],
  ];
}
