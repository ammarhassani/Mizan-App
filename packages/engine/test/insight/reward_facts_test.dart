import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  late tz.Location rz;
  late DayClock clock;
  late PathDef gymPath;
  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    gymPath = PathDef.fromJson(
      (jsonDecode(
                File(
                  '../../assets/content/paths/gym_visits.json',
                ).readAsStringSync(),
              )
              as Map)
          .cast(),
    );
  });

  Item item(String id, CivilDate start, {ItemKind kind = ItemKind.habit}) =>
      Item(
        id: id,
        kind: kind,
        name: id,
        timings: const [AnytimeTiming(AnytimePeriod.day)],
        repeat: const DailyRepeat(),
        startDate: start,
        habitClass: kind == ItemKind.habit ? HabitClass.life : null,
      );

  ItemHistory one(Item i) => ItemHistory(i.id, [ItemRevision(i.startDate, i)]);

  LogEvent done(String id, CivilDate d, {String tag = ''}) => clock.stamp(
    id: '$id-${d.toIso()}$tag',
    at: tz.TZDateTime(rz, d.year, d.month, d.day, 12),
    ref: ItemRef.item(id),
    kind: EventKind.done,
  );

  DayContext ctx(ItemHistory h, List<LogEvent> evs, CivilDate day) =>
      DayContext(
        clock: clock,
        mizanDay: day,
        items: {h.id: h},
        events: EffectiveEvents(evs),
        seasons: const SeasonPack([]),
        settings: clock.settings,
      );

  PathEnrollment enroll(CivilDate start) => PathEnrollment(
    itemId: 'gym',
    pathId: gymPath.id,
    contentVersion: gymPath.version,
    floor: 1,
    startedOn: start,
  );

  const dec1 = CivilDate(2026, 12, 1);
  final gym = one(item('gym', dec1));
  List<LogEvent> days(int n) => [
    for (var i = 0; i < n; i++) done('gym', dec1.addDays(i)),
  ];

  RewardFact? factFor(
    List<LogEvent> evs, {
    bool path = true,
    ItemHistory? h,
    CivilDate? day,
  }) {
    final last = evs.last;
    return rewardFactFor(
      last,
      item: h ?? gym,
      ctx: ctx(h ?? gym, evs, day ?? last.mizanDay),
      path: path ? gymPath : null,
      enrollment: path ? enroll(dec1) : null,
    );
  }

  test('a completion that finishes a rung and sets a best run: rungDone', () {
    expect(factFor(days(4)), const RewardFact('rungDone', {'rung': 'r0'}));
  });

  test('stepReached: step 2 of 4 on the second visit', () {
    expect(
      factFor(days(2)),
      const RewardFact('stepReached', {'step': 2, 'of': 4}),
    );
  });

  test('bestRun without a path', () {
    expect(
      factFor(days(5), path: false),
      const RewardFact('bestRun', {'run': 5}),
    );
  });

  test('countSinceRamadan when no run record is set', () {
    // A second completion on the same day changes no run.
    final evs = [...days(3), done('gym', dec1.addDays(2), tag: 'b')];
    final fact = factFor(evs, path: false)!;
    expect(fact.templateId, 'countSinceRamadan');
    expect(fact.args, {'n': 3});
  });

  test('countSinceMonth on the last day of a 355-day Hijri year', () {
    // Ramadan is more than 354 days back only on that day; find one.
    late CivilDate day;
    for (var y = 1448; y < 1470; y++) {
      final a = civilOf(HijriDate(y, 9, 1)),
          b = civilOf(HijriDate(y + 1, 9, 1));
      if (a.daysUntil(b) == 355) {
        day = b.addDays(-1);
        break;
      }
    }
    final h = one(item('gym', day.addDays(-5)));
    final evs = [
      for (var i = 0; i < 3; i++) done('gym', day.addDays(-2 + i)),
      done('gym', day, tag: 'b'),
    ];
    final fact = factFor(evs, path: false, h: h)!;
    final first = civilOf(
      HijriDate(clock.hijriDaytime(day).year, clock.hijriDaytime(day).month, 1),
    );
    expect(fact.templateId, 'countSinceMonth');
    expect(
      fact.args['n'],
      evs
          .map((e) => e.mizanDay)
          .toSet()
          .where((d) => d.compareTo(first) >= 0)
          .length,
    );
  });

  test('non-habits get no fact', () {
    final task = one(item('t', dec1, kind: ItemKind.task));
    final evs = [done('t', dec1)];
    expect(factFor(evs, path: false, h: task), isNull);
  });

  test('deterministic', () {
    expect(factFor(days(4)), factFor(days(4)));
  });
}
