import 'dart:convert';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  late tz.Location rz;
  late DayClock clock;
  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
  });

  const start = CivilDate(2026, 12, 1);
  tz.TZDateTime t(int day, int hour, [int minute = 0]) =>
      tz.TZDateTime(rz, 2026, 12, day, hour, minute);

  Item item(
    String id,
    ItemKind kind,
    List<Timing> timings, {
    bool critical = false,
    bool lock = false,
    RepeatRule repeat = const DailyRepeat(),
  }) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: timings,
    repeat: repeat,
    startDate: start,
    critical: critical,
    showNameOnLockScreen: lock,
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
  );

  List<PlannedNotification> plan(
    tz.TZDateTime from,
    List<Item> items, {
    List<LogEvent> events = const [],
    NotificationPrefs? prefs,
    Duration horizon = const Duration(hours: 48),
    int budget = 64,
  }) {
    final ev = EffectiveEvents(events);
    return planNotifications(
      from: from,
      contextFor: (d) => DayContext(
        clock: clock,
        mizanDay: d,
        items: {
          for (final i in items)
            i.id: ItemHistory(i.id, [ItemRevision(start, i)]),
        },
        events: ev,
        seasons: const SeasonPack([]),
      ),
      prefs: prefs ?? NotificationPrefs.defaults(),
      horizon: horizon,
      budget: budget,
    );
  }

  final allAdhan = NotificationPrefs.defaults().copyWith(
    adhan: {for (final p in PrayerId.values) p: true},
  );
  final met = item('met', ItemKind.intake, const [
    FixedTiming(ClockRef(8, 0)),
  ], critical: true);
  late tz.TZDateTime from;
  setUpAll(() => from = t(14, 0));

  test('budget 64 keeps every critical notification (R9)', () {
    final many = [
      for (var i = 0; i < 48; i++)
        item('task$i', ItemKind.task, [
          FixedTiming(ClockRef(i ~/ 2, (i % 2) * 30)),
        ]),
    ];
    final crit = [
      item('c1', ItemKind.intake, const [
        FixedTiming(ClockRef(9, 0)),
      ], critical: true),
      item('c2', ItemKind.intake, const [
        FixedTiming(ClockRef(21, 0)),
      ], critical: true),
    ];
    final uncapped = plan(
      from,
      [...many, ...crit],
      prefs: allAdhan,
      budget: 1000,
    );
    expect(
      uncapped.where((n) => n.channel == NotificationChannel.task).length,
      greaterThanOrEqualTo(70),
    );
    final out = plan(from, [...many, ...crit], prefs: allAdhan);
    expect(out.length, 64);
    // Lower channels lose out to tasks once the budget is full.
    expect(out.where((n) => n.channel == NotificationChannel.adhan), isEmpty);
    expect(out.where((n) => n.channel == NotificationChannel.digest), isEmpty);
    final critAll = uncapped.where(
      (n) => n.channel == NotificationChannel.critical,
    );
    expect(critAll.length, 8);
    expect(
      out.where((n) => n.channel == NotificationChannel.critical).length,
      8,
    );
    for (var i = 1; i < out.length; i++) {
      expect(out[i].at.isBefore(out[i - 1].at), isFalse);
    }
  });

  test('a from instant in another zone plans the same (R79)', () {
    final local = t(15, 10);
    final pago = tz.TZDateTime.from(local, tz.getLocation('Pacific/Pago_Pago'));
    expect(pago.day, 14);
    final want = plan(local, [met], prefs: allAdhan);
    expect(want.where((n) => n.at.day == 17), isNotEmpty);
    expect(plan(pago, [met], prefs: allAdhan), want);
  });

  test('ids are stable across two calls', () {
    final a = plan(from, [met], prefs: allAdhan);
    final b = plan(from, [met], prefs: allAdhan);
    expect([for (final n in a) n.id], [for (final n in b) n.id]);
    expect(a, b);
    expect(a.map((n) => n.id).toSet().length, a.length);
  });

  test('excused suppresses adhan', () {
    final excused = clock.stamp(
      id: 's1',
      at: t(13, 12),
      ref: const ItemRef.none(),
      kind: EventKind.stateStarted,
      payload: {'type': 'excused'},
    );
    expect(
      plan(
        from,
        [],
        events: [excused],
        prefs: allAdhan,
      ).where((n) => n.channel == NotificationChannel.adhan),
      isEmpty,
    );
    expect(
      plan(
        from,
        [],
        prefs: allAdhan,
      ).where((n) => n.channel == NotificationChannel.adhan),
      isNotEmpty,
    );
  });

  final water = item('water', ItemKind.intake, const [
    AnytimeTiming(AnytimePeriod.day),
  ]);

  test('calm mode drops digests', () {
    final normal = plan(from, [water]);
    expect(
      normal.where((n) => n.channel == NotificationChannel.digest),
      isNotEmpty,
    );
    final calm = plan(from, [
      water,
      met,
    ], prefs: allAdhan.copyWith(calmMode: true, axiomStartReminder: true));
    expect(calm.map((n) => n.channel).toSet(), {
      NotificationChannel.critical,
      NotificationChannel.adhan,
    });
  });

  test('a timed intake whose amounts reach its target raises no digest '
      '(R18)', () {
    final shake = item('shake', ItemKind.intake, const [
      FixedTiming(ClockRef(14, 0)),
    ]).copyWith(amountType: AmountType.measure, unit: 'ml', target: 500);
    List<PlannedNotification> digests(List<LogEvent> events) =>
        plan(from, [shake], events: events)
            .where((n) => n.channel == NotificationChannel.digest)
            .where((n) => n.id.startsWith('digest|2026-12-14'))
            .toList();
    expect(digests(const []), isNotEmpty);
    final full = clock.stamp(
      id: 'sh',
      at: t(14, 5, 30),
      ref: const ItemRef.item('shake'),
      kind: EventKind.amountAdded,
      amount: 500,
    );
    expect(digests([full]), isEmpty);
  });

  test('a habit credited by a bare done raises no digest (R83)', () {
    final wird = item('wird', ItemKind.habit, const [
      AnytimeTiming(AnytimePeriod.day),
    ]).copyWith(amountType: AmountType.count, unit: 'pages', target: 10);
    final done = clock.stamp(
      id: 'w',
      at: t(14, 5, 30),
      ref: const ItemRef.item('wird'),
      kind: EventKind.done,
    );
    final digests = plan(from, [wird], events: [done])
        .where((n) => n.channel == NotificationChannel.digest)
        .where((n) => n.id.startsWith('digest|2026-12-14'));
    expect(digests, isEmpty);
  });

  test('an anytime critical dose answered Skipped raises no digest (R12)', () {
    final iron = item('iron', ItemKind.intake, const [
      AnytimeTiming(AnytimePeriod.day),
    ]).copyWith(critical: true);
    List<PlannedNotification> digests(List<LogEvent> events) =>
        plan(from, [iron], events: events)
            .where((n) => n.channel == NotificationChannel.digest)
            .where((n) => n.id.startsWith('digest|2026-12-14'))
            .toList();
    expect(digests(const []), isNotEmpty);
    final skipped = clock.stamp(
      id: 'i',
      at: t(14, 5, 30),
      ref: const ItemRef.item('iron'),
      kind: EventKind.doseSkipped,
      occurrenceKey: occurrenceKey(
        const ItemRef.item('iron'),
        const CivilDate(2026, 12, 14),
        0,
      ),
    );
    expect(digests([skipped]), isEmpty);
  });

  test('digest with count 0 is skipped', () {
    expect(
      plan(from, []).where((n) => n.channel == NotificationChannel.digest),
      isEmpty,
    );
    final d = plan(from, [
      water,
    ]).where((n) => n.channel == NotificationChannel.digest).first;
    expect(d.args, {'count': '1', 'names': '["water"]'});
    expect(d.level, InterruptionLevel.passive);
    expect(d.exact, isFalse);
    expect(
      d.at,
      clock
          .prayerDay(const CivilDate(2026, 12, 14))
          .start[PrayerId.fajr]!
          .add(kDigestDelay),
    );
  });

  test('lock screen: generic by default, named when opted in', () {
    final g = plan(from, [
      met,
    ]).where((n) => n.channel == NotificationChannel.critical);
    expect(g.map((n) => n.templateId).toSet(), {'reminder.generic'});
    expect(g.every((n) => n.args.isEmpty), isTrue);
    final named = plan(from, [
      item(
        'met',
        ItemKind.intake,
        const [FixedTiming(ClockRef(8, 0))],
        critical: true,
        lock: true,
      ),
    ]).where((n) => n.channel == NotificationChannel.critical);
    expect(named.map((n) => n.templateId).toSet(), {'reminder.named'});
    expect(named.first.args, {'name': 'met'});
  });

  test('follow-up at +30 min, same template, time-sensitive and exact', () {
    final c = plan(from, [
      met,
    ]).where((n) => n.channel == NotificationChannel.critical).toList();
    final first = c.firstWhere((n) => !n.id.endsWith(':followup'));
    final fu = c.firstWhere((n) => n.id == '${first.id}:followup');
    expect(first.at, t(14, 8));
    expect(fu.at, t(14, 8, 30));
    expect(fu.templateId, first.templateId);
    expect(fu.level, InterruptionLevel.timeSensitive);
    expect(fu.exact, isTrue);
    expect(first.id, startsWith('critical|item:met|2026-12-14|0'));
  });

  test('answered critical occurrence is skipped', () {
    final key = occurrenceKey(
      const ItemRef.item('met'),
      const CivilDate(2026, 12, 14),
      0,
    );
    final took = clock.stamp(
      id: 'e1',
      at: t(14, 7, 55),
      ref: const ItemRef.item('met'),
      kind: EventKind.taken,
      occurrenceKey: key,
    );
    final out = plan(
      from,
      [met],
      events: [took],
    ).where((n) => n.channel == NotificationChannel.critical);
    expect(out.where((n) => n.occurrenceKey == key), isEmpty);
  });

  test('horizon is half-open: [from, from + horizon)', () {
    final out = plan(from, [met], horizon: const Duration(hours: 8));
    expect(
      out.where((n) => n.channel == NotificationChannel.critical),
      isEmpty,
    );
    final out2 = plan(from, [
      met,
    ], horizon: const Duration(hours: 8, minutes: 1));
    expect(
      out2
          .where((n) => n.channel == NotificationChannel.critical)
          .map((n) => n.at),
      [t(14, 8)],
    );
    expect(plan(t(14, 8), [met]).first.at, t(14, 8));
  });

  test('NotificationPrefs JSON round trip', () {
    final p = NotificationPrefs.defaults().copyWith(
      adhan: {PrayerId.fajr: true},
      axiomStartReminder: true,
    );
    final back = NotificationPrefs.fromJson(
      jsonDecode(jsonEncode(p.toJson())) as Map<String, Object?>,
    );
    expect(back, p);
    expect(back.hashCode, p.hashCode);
    expect(NotificationPrefs.defaults().digestAfter, [
      PrayerId.fajr,
      PrayerId.dhuhr,
      PrayerId.maghrib,
    ]);
  });

  test(
    'digestAfter is de-duplicated in order, defaulted when missing (R90)',
    () {
      const fajr = PrayerId.fajr, dhuhr = PrayerId.dhuhr;
      expect(NotificationPrefs(digestAfter: [dhuhr, fajr, dhuhr]).digestAfter, [
        dhuhr,
        fajr,
      ]);
      expect(
        NotificationPrefs.fromJson(const {}).digestAfter,
        NotificationPrefs.defaults().digestAfter,
      );
      expect(
        NotificationPrefs.fromJson(const {
          'digestAfter': ['fajr', 'fajr'],
        }).digestAfter,
        [fajr],
      );
    },
  );

  test('at most kMaxDigestsPerDay digests a day, even from prefs restored '
      'with more (spec 6.14)', () {
    final names = [for (final p in PrayerId.values) p.name];
    expect(NotificationPrefs(digestAfter: PrayerId.values).digestAfter, [
      PrayerId.fajr,
      PrayerId.dhuhr,
      PrayerId.asr,
    ]);
    final restored = NotificationPrefs.fromJson({'digestAfter': names});
    expect(restored.digestAfter, hasLength(kMaxDigestsPerDay));
    final perDay = <String, int>{};
    for (final n in plan(from, [water], prefs: restored)) {
      if (n.channel != NotificationChannel.digest) continue;
      final day = n.id.split('|')[1];
      perDay[day] = (perDay[day] ?? 0) + 1;
    }
    expect(perDay, isNotEmpty);
    expect(perDay.values, everyElement(lessThanOrEqualTo(3)));
  });

  group('fix round 1', () {
    List<PlannedNotification> digests(List<PlannedNotification> l) =>
        l.where((n) => n.channel == NotificationChannel.digest).toList();
    String? count(List<PlannedNotification> l, String prayer) => digests(l)
        .where((n) => n.id == 'digest|2026-12-14|$prayer')
        .firstOrNull
        ?.args['count'];
    final grad = item('grad', ItemKind.habit, const [
      FixedTiming(ClockRef(9, 30)),
    ]).copyWith(mode: ItemMode.graduated);

    test('digest counts timed habit and non-critical intake per window', () {
      final habit = item('hab', ItemKind.habit, const [
        FixedTiming(ClockRef(9, 0)),
      ]);
      final vit = item('vit', ItemKind.intake, const [
        FixedTiming(ClockRef(14, 0)),
      ]);
      final out = plan(from, [habit, vit, grad, met]);
      expect(count(out, 'fajr'), '1'); // habit only; ends at the Dhuhr digest
      expect(count(out, 'dhuhr'), '1'); // vit only
    });

    test('a graduated timed habit does not raise a digest', () {
      expect(digests(plan(from, [grad])), isEmpty);
    });

    test('excused: digest from a hidden prayer-tagged habit is skipped', () {
      final h = item('sunnah', ItemKind.habit, const [
        FixedTiming(ClockRef(9, 0)),
      ]).copyWith(tags: {kTagPrayer});
      expect(digests(plan(from, [h])), isNotEmpty);
      final excused = clock.stamp(
        id: 's1',
        at: t(13, 12),
        ref: const ItemRef.none(),
        kind: EventKind.stateStarted,
        payload: {'type': 'excused'},
      );
      expect(digests(plan(from, [h], events: [excused])), isEmpty);
    });

    test('task notification: task.upcoming, active, not exact', () {
      final task = item(
        'doctor',
        ItemKind.task,
        const [FixedTiming(ClockRef(16, 0))],
        repeat: const OnceRepeat(CivilDate(2026, 12, 14)),
      ).copyWith(reminderLead: const Duration(hours: 1));
      final n = plan(from, [
        task,
      ]).where((n) => n.channel == NotificationChannel.task).single;
      expect(n.templateId, 'task.upcoming');
      expect(n.args, {'name': 'doctor'});
      expect(n.at, t(14, 15));
      expect(n.level, InterruptionLevel.active);
      expect(n.exact, isFalse);
    });

    test('axiom start reminder: off by default, passive, off in calm mode', () {
      final work = item('work', ItemKind.axiom, const [
        WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
      ]);
      bool isAxiom(PlannedNotification n) =>
          n.channel == NotificationChannel.axiom;
      expect(plan(from, [work]).where(isAxiom), isEmpty);
      final on = NotificationPrefs.defaults().copyWith(
        axiomStartReminder: true,
      );
      final n = plan(from, [work], prefs: on).where(isAxiom).first;
      expect(n.templateId, 'axiom.start');
      expect(n.args, {'name': 'work'});
      expect(n.at, t(14, 7));
      expect(n.level, InterruptionLevel.passive);
      expect(n.exact, isFalse);
      expect(
        plan(from, [work], prefs: on.copyWith(calmMode: true)).where(isAxiom),
        isEmpty,
      );
    });

    test('follow-up inside the window survives when its initial is past', () {
      final out = plan(t(14, 8, 10), [
        met,
      ]).where((n) => n.channel == NotificationChannel.critical).toList();
      expect(out.first.id, endsWith(':followup'));
      expect(out.first.at, t(14, 8, 30));
      expect(out.where((n) => n.at == t(14, 8)), isEmpty);
    });
  });
}
