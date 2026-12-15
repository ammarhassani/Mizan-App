import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

// R21: a prayer made up on a later day counts for the day it was missed,
// by its occurrence key, and never hides that prayer on the day it is
// logged (red line 1). Spec §6.4, Muslim 684.
void main() {
  late DayClock clock;
  setUpAll(() {
    initEngineTimeZones();
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
  });

  const sun = CivilDate(2026, 12, 13), mon = CivilDate(2026, 12, 14);
  tz.TZDateTime at(CivilDate d, int h, [int m = 0]) =>
      tz.TZDateTime(clock.loc.zone, d.year, d.month, d.day, h, m);
  final isha = ItemRef.prayer(PrayerId.isha);

  var n = 0;
  LogEvent ev(
    tz.TZDateTime t,
    EventKind kind, {
    String? key,
    Map<String, Object?> payload = const {},
  }) => clock.stamp(
    id: 'e${n++}',
    at: t,
    ref: isha,
    kind: kind,
    occurrenceKey: key,
    payload: payload,
  );

  /// Sunday's Isha, missed, made up on Monday at 07:00.
  LogEvent madeUp() =>
      ev(at(mon, 7), EventKind.madeUp, key: occurrenceKey(isha, sun, 0));

  DayContext ctx(CivilDate d, List<LogEvent> e) => DayContext(
    clock: clock,
    mizanDay: d,
    items: const {},
    events: EffectiveEvents(e),
    seasons: const SeasonPack([]),
  );
  Iterable<ItemRef> cards(tz.TZDateTime now, List<LogEvent> e) =>
      buildNowQueue(now, ctx(mon, e)).cards.map((c) => c.ref);
  Iterable<ItemRef> open(DayReview r) => r.open.map((c) => c.ref);

  test("prayerLogDay: a make-up's own day by its key, else the day logged", () {
    expect(madeUp().mizanDay, mon);
    expect(prayerLogDay(madeUp()), sun);
    expect(prayerLogDay(ev(at(mon, 7), EventKind.madeUp)), mon);
    expect(
      prayerLogDay(
        ev(at(mon, 19), EventKind.done, key: occurrenceKey(isha, sun, 0)),
      ),
      mon,
    );
  });

  test("Sunday's Isha made up on Monday is done on Sunday, open nowhere", () {
    final e = [madeUp()];
    final sunday = dayReview(ctx(sun, e), at(mon, 8));
    expect(sunday.done, contains(isha));
    expect(open(sunday), isNot(contains(isha)));
    expect(open(sunday), contains(ItemRef.prayer(PrayerId.maghrib)));
    expect(dayReview(ctx(mon, e), at(mon, 8)).done, isNot(contains(isha)));
  });

  test("Monday's Isha card is unaffected tonight", () {
    expect(cards(at(mon, 19), [madeUp()]), contains(isha));
    // Monday's own log still hides it.
    expect(
      cards(at(mon, 19, 30), [
        madeUp(),
        ev(at(mon, 19), EventKind.done, key: occurrenceKey(isha, mon, 0)),
      ]),
      isNot(contains(isha)),
    );
  });

  test('an old make-up without a key keeps the day it was logged', () {
    final old = ev(at(mon, 19), EventKind.madeUp);
    expect(cards(at(mon, 19, 30), [old]), isNot(contains(isha)));
    expect(open(dayReview(ctx(sun, [old]), at(mon, 20))), contains(isha));
  });

  test('undone, the missed day is open again', () {
    final m = madeUp();
    final undo = clock.stamp(
      id: 'undo',
      at: at(mon, 7, 5),
      ref: isha,
      kind: EventKind.undo,
      payload: {'eventId': m.id},
    );
    final sunday = dayReview(ctx(sun, [m, undo]), at(mon, 8));
    expect(sunday.done, isNot(contains(isha)));
    expect(open(sunday), contains(isha));
  });

  test('a make-up never counts as within its window', () {
    expect(
      prayerConsistency(
        PrayerId.isha,
        mon,
        events: EffectiveEvents([madeUp()]),
        periods: const [],
        clock: clock,
      ).withinWindow,
      0,
    );
  });
}
