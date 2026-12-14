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

  test('countSinceMonth in Rajab, with no run record set', () {
    const day = CivilDate(2026, 12, 14);
    final h = one(item('gym', day.addDays(-3)));
    // A second completion on the same day changes no run.
    final evs = [
      for (var i = -2; i <= 0; i++) done('gym', day.addDays(i)),
      done('gym', day, tag: 'b'),
    ];
    final hj = clock.hijriDaytime(day);
    expect(hj.month, 7);
    final first = civilOf(HijriDate(hj.year, 7, 1));
    final n = {
      for (final e in evs) e.mizanDay,
    }.where((d) => d.compareTo(first) >= 0).length;
    expect(
      factFor(evs, path: false, h: h),
      RewardFact('countSinceMonth', {'n': n}),
    );
  });

  test('countSinceRamadan in Shawwal counts since 1 Ramadan', () {
    const day = CivilDate(2027, 3, 15);
    expect(clock.hijriDaytime(day).month, 10);
    final h = one(item('gym', const CivilDate(2027, 2, 8)));
    final evs = [
      done('gym', const CivilDate(2027, 2, 8)),
      done('gym', const CivilDate(2027, 2, 20)),
      done('gym', const CivilDate(2027, 3, 14)),
      done('gym', day),
      done('gym', day, tag: 'b'),
    ];
    expect(
      factFor(evs, path: false, h: h),
      const RewardFact('countSinceRamadan', {'n': 4}),
    );
  });

  test('an undone completion gets no fact', () {
    final c = done('gym', dec1);
    final undo = clock.stamp(
      id: 'u',
      at: tz.TZDateTime(rz, 2026, 12, 1, 13),
      ref: const ItemRef.none(),
      kind: EventKind.undo,
      payload: {'eventId': c.id},
    );
    expect(rewardFactFor(c, item: gym, ctx: ctx(gym, [c, undo], dec1)), isNull);
  });

  test('a skipped event or another item\'s event gets no fact', () {
    final skipped = clock.stamp(
      id: 'sk',
      at: tz.TZDateTime(rz, 2026, 12, 2, 12),
      ref: const ItemRef.item('gym'),
      kind: EventKind.skipped,
    );
    final other = done('other', dec1);
    for (final c in [skipped, other]) {
      expect(
        rewardFactFor(
          c,
          item: gym,
          ctx: ctx(gym, [done('gym', dec1), c], dec1.addDays(1)),
        ),
        isNull,
      );
    }
  });

  test('a first-ever completion is not a best run', () {
    expect(
      factFor([done('gym', dec1)], path: false)?.templateId,
      'countSinceMonth',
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
