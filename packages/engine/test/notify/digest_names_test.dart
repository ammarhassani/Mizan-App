import 'dart:convert';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

// Digest names (red line 4: never a critical intake) and the muhasabah
// reminder.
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
  const d = CivilDate(2026, 12, 14);
  tz.TZDateTime t(int day, int hour, [int minute = 0]) =>
      tz.TZDateTime(rz, 2026, 12, day, hour, minute);

  Item item(String id, ItemKind kind, List<Timing> timings) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: timings,
    repeat: const DailyRepeat(),
    startDate: start,
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
  );
  Item anytime(String id) =>
      item(id, ItemKind.intake, const [AnytimeTiming(AnytimePeriod.day)]);

  List<PlannedNotification> plan(
    List<Item> items, {
    List<LogEvent> events = const [],
    NotificationPrefs? prefs,
  }) {
    final ev = EffectiveEvents(events);
    return planNotifications(
      from: t(14, 0),
      contextFor: (day) => DayContext(
        clock: clock,
        mizanDay: day,
        items: {
          for (final i in items)
            i.id: ItemHistory(i.id, [ItemRevision(start, i)]),
        },
        events: ev,
        seasons: const SeasonPack([]),
      ),
      prefs: prefs ?? NotificationPrefs.defaults(),
    );
  }

  Map<String, String> fajrDigest(List<Item> items, [List<LogEvent>? ev]) =>
      plan(
        items,
        events: ev ?? const [],
      ).firstWhere((n) => n.id == 'digest|${d.toIso()}|fajr').args;

  test('names: up to three, in queue order', () {
    final walk = item('walk', ItemKind.habit, const [
      FixedTiming(ClockRef(9, 0)),
    ]);
    final vit = item('vit', ItemKind.intake, const [
      FixedTiming(ClockRef(8, 0)),
    ]);
    final args = fajrDigest([vit, walk, anytime('water'), anytime('zinc')]);
    expect(args['count'], '4');
    // A timed habit comes before timed intake, both before Today's list.
    expect(jsonDecode(args['names']!), ['walk', 'vit', 'water']);
  });

  test('names never include a critical intake, even named on lock', () {
    final pills = anytime(
      'pills',
    ).copyWith(critical: true, showNameOnLockScreen: true);
    final args = fajrDigest([pills, anytime('water')]);
    expect(args['count'], '2');
    expect(jsonDecode(args['names']!), ['water']);
    expect(args['names'], isNot(contains('pills')));
  });

  test('a counted habit is not in the digest', () {
    final tasbih = item('tasbih', ItemKind.habit, const [
      AfterEventTiming(PrayerStartAnchor(PrayerId.fajr)),
      FixedTiming(ClockRef(9, 0)),
    ]).copyWith(target: 2);
    LogEvent log(EventKind kind, {int? index, double? amount}) => clock.stamp(
      id: 'e${kind.name}',
      at: t(14, 5, 25),
      ref: const ItemRef.item('tasbih'),
      kind: kind,
      occurrenceKey: index == null
          ? null
          : occurrenceKey(const ItemRef.item('tasbih'), d, index),
      amount: amount,
    );
    expect(fajrDigest([tasbih, anytime('water')])['count'], '2');
    // One of two done: not yet counted, the 09:00 one is still open.
    final first = log(EventKind.done, index: 0);
    expect(fajrDigest([tasbih, anytime('water')], [first])['count'], '2');
    final args = fajrDigest(
      [tasbih, anytime('water')],
      [log(EventKind.amountAdded, amount: 2)],
    );
    expect(args['count'], '1');
    expect(jsonDecode(args['names']!), ['water']);
  });

  test('a skipped axiom-held entry is not open', () {
    final work = item('work', ItemKind.axiom, const [
      WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
    ]);
    final vit = item('vit', ItemKind.intake, const [
      WindowTiming(ClockRef(8, 0), ClockRef(11, 0)),
    ]);
    // By the Dhuhr digest Vitamin D is on Today's list, held by work.
    PlannedNotification? dhuhr(List<LogEvent> events) => plan(
      [work, vit],
      events: events,
    ).where((n) => n.id == 'digest|${d.toIso()}|dhuhr').firstOrNull;
    expect(dhuhr(const [])?.args['count'], '1');
    final skipped = clock.stamp(
      id: 's',
      at: t(14, 9),
      ref: const ItemRef.item('vit'),
      kind: EventKind.skipped,
      occurrenceKey: occurrenceKey(const ItemRef.item('vit'), d, 0),
    );
    expect(dhuhr([skipped]), isNull);
  });

  group('muhasabah reminder', () {
    bool isMuhasabah(PlannedNotification n) => n.templateId == 'muhasabah';

    test('off by default; on, one passive a day at Isha + 45 min', () {
      expect(plan(const []).where(isMuhasabah), isEmpty);
      final on = NotificationPrefs.defaults().copyWith(muhasabahReminder: true);
      final out = plan(const [], prefs: on).where(isMuhasabah).toList();
      expect(
        [for (final n in out) n.at],
        [
          for (final day in [d, d.addDays(1)])
            clock.prayerDay(day).start[PrayerId.isha]!.add(kMuhasabahDelay),
        ],
      );
      expect(kMuhasabahDelay, const Duration(minutes: 45));
      expect(out.first.level, InterruptionLevel.passive);
      expect(out.first.exact, isFalse);
      expect(
        plan(const [], prefs: on.copyWith(calmMode: true)).where(isMuhasabah),
        isEmpty,
      );
    });

    test('prefs JSON: round trip, and old data without the key', () {
      final p = NotificationPrefs.defaults().copyWith(muhasabahReminder: true);
      final back = NotificationPrefs.fromJson(
        jsonDecode(jsonEncode(p.toJson())) as Map<String, Object?>,
      );
      expect(back, p);
      expect(back.muhasabahReminder, isTrue);
      expect(NotificationPrefs.fromJson(const {}).muhasabahReminder, isFalse);
      expect(p, isNot(NotificationPrefs.defaults()));
    });
  });
}
