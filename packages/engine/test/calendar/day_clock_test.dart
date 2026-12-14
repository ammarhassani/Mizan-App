import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  initEngineTimeZones();
  const riyadh = GeoLocation(24.7136, 46.6753, 'Asia/Riyadh');
  final rz = tz.getLocation('Asia/Riyadh');
  final clock = DayClock(
    riyadh,
    PrayerSettings.defaults(method: CalcMethod.ummAlQura),
  );
  const d = CivilDate(2026, 12, 14);

  test('mizanDayOf: post-midnight belongs to previous day', () {
    expect(clock.mizanDayOf(tz.TZDateTime(rz, 2026, 12, 15, 0, 30)), d);
    expect(clock.mizanDayOf(tz.TZDateTime(rz, 2026, 12, 14, 5, 10)), d);
    expect(
      clock.mizanDayOf(tz.TZDateTime(rz, 2026, 12, 14, 4, 0)),
      d.addDays(-1),
    );
  });

  test('hijri changes at Maghrib', () {
    expect(
      clock.hijriAt(tz.TZDateTime(rz, 2026, 12, 14, 17, 10)),
      const HijriDate(1448, 7, 6),
    );
    expect(clock.hijriDaytime(d), const HijriDate(1448, 7, 5));
    expect(
      clock.hijriAt(tz.TZDateTime(rz, 2026, 12, 14, 12)),
      const HijriDate(1448, 7, 5),
    );
  });

  test('resolveClock rolls pre-Fajr times to next civil day', () {
    expect(
      clock.resolveClock(d, const ClockRef(1, 0)),
      tz.TZDateTime(rz, 2026, 12, 15, 1, 0),
    );
    expect(
      clock.resolveClock(d, const ClockRef(9, 0)),
      tz.TZDateTime(rz, 2026, 12, 14, 9, 0),
    );
  });

  test('mizanDayWindow spans Fajr to next Fajr', () {
    final w = clock.mizanDayWindow(d);
    expect(w.start, clock.prayerDay(d).start[PrayerId.fajr]);
    expect(w.end, clock.prayerDay(d).nextFajr);
  });

  test('stamp fills mizanDay, hijri, tz and UTC', () {
    final at = tz.TZDateTime(rz, 2026, 12, 15, 0, 30);
    final e = clock.stamp(
      id: 'e1',
      at: at,
      ref: ItemRef.prayer(PrayerId.isha),
      kind: EventKind.done,
    );
    expect(e.mizanDay, d);
    expect(e.hijri, const HijriDate(1448, 7, 6));
    expect(e.tzName, 'Asia/Riyadh');
    expect(e.occurredAtUtc, DateTime.utc(2026, 12, 14, 21, 30));
  });

  test('an instant in another zone is judged in the clock\'s zone (R79)', () {
    final ny = tz.getLocation('America/New_York');
    // 06:00 Riyadh (after Fajr) on 12-15 is 22:00 on 12-14 in New York.
    final morning = tz.TZDateTime(rz, 2026, 12, 15, 6);
    expect(clock.mizanDayOf(tz.TZDateTime.from(morning, ny)), d.addDays(1));
    // 18:00 Riyadh (after Maghrib) is 10:00 in New York.
    final evening = tz.TZDateTime(rz, 2026, 12, 14, 18);
    final inNy = tz.TZDateTime.from(evening, ny);
    expect(clock.hijriAt(inNy), const HijriDate(1448, 7, 6));
    final e = clock.stamp(
      id: 'e',
      at: inNy,
      ref: ItemRef.prayer(PrayerId.maghrib),
      kind: EventKind.done,
    );
    expect((e.mizanDay, e.hijri), (d, const HijriDate(1448, 7, 6)));
  });

  test('New York DST-change date: 03:30 EDT belongs to previous Mizan day', () {
    final ny = tz.getLocation('America/New_York');
    final c = DayClock(
      const GeoLocation(40.7128, -74.0060, 'America/New_York'),
      PrayerSettings.defaults(method: CalcMethod.northAmerica),
    );
    final t = tz.TZDateTime(ny, 2027, 3, 14, 3, 30);
    expect(t.timeZoneOffset, const Duration(hours: -4));
    expect(c.mizanDayOf(t), const CivilDate(2027, 3, 13));
  });
}
