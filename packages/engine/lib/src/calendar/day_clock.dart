import 'package:timezone/timezone.dart' as tz;

import '../core/civil_date.dart';
import '../core/hijri.dart';
import '../core/location.dart';
import '../core/time_window.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/timing.dart';
import '../prayer/prayer_day.dart';
import '../prayer/prayer_settings.dart';

/// Answers "which Mizan day / Hijri date is this instant" for one location.
final class DayClock {
  final GeoLocation loc;
  final PrayerSettings settings;
  final Map<CivilDate, PrayerDay> _cache = {};
  final Map<CivilDate, HijriDate> _hijri = {};

  DayClock(this.loc, this.settings);

  PrayerDay prayerDay(CivilDate civil) =>
      _cache.putIfAbsent(civil, () => computePrayerDay(civil, loc, settings));

  tz.TZDateTime _fajr(CivilDate d) => prayerDay(d).start[PrayerId.fajr]!;

  /// [t] in this clock's zone: wall-clock fields of another zone would name
  /// another day (R79).
  tz.TZDateTime _local(tz.TZDateTime t) => tz.TZDateTime.from(t, loc.zone);

  CivilDate mizanDayOf(tz.TZDateTime t) {
    t = _local(t);
    final c = CivilDate(t.year, t.month, t.day);
    return t.isBefore(_fajr(c)) ? c.addDays(-1) : c;
  }

  TimeWindow mizanDayWindow(CivilDate mizanDay) {
    final p = prayerDay(mizanDay);
    return TimeWindow(p.start[PrayerId.fajr]!, p.nextFajr);
  }

  /// Hijri date flips at Maghrib of the civil day.
  HijriDate hijriAt(tz.TZDateTime t) {
    t = _local(t);
    final c = CivilDate(t.year, t.month, t.day);
    final afterMaghrib = !t.isBefore(prayerDay(c).start[PrayerId.maghrib]!);
    return hijriOf(
      afterMaghrib ? c.addDays(1) : c,
      offsetDays: settings.hijriOffsetDays,
    );
  }

  /// Cached: the settings are fixed per clock, and a consistency count asks
  /// once per unit of a habit's whole history.
  HijriDate hijriDaytime(CivilDate mizanDay) => _hijri.putIfAbsent(
    mizanDay,
    () => hijriOf(mizanDay, offsetDays: settings.hijriOffsetDays),
  );

  tz.TZDateTime resolveClock(CivilDate mizanDay, ClockRef c) {
    final zone = loc.zone;
    // Non-existent local times (DST gap) are normalised forward by TZDateTime.
    final same = tz.TZDateTime(
      zone,
      mizanDay.year,
      mizanDay.month,
      mizanDay.day,
      c.hour,
      c.minute,
    );
    if (!same.isBefore(_fajr(mizanDay))) return same;
    final n = mizanDay.addDays(1);
    return tz.TZDateTime(zone, n.year, n.month, n.day, c.hour, c.minute);
  }

  LogEvent stamp({
    required String id,
    required tz.TZDateTime at,
    required ItemRef ref,
    required EventKind kind,
    String? occurrenceKey,
    double? amount,
    Map<String, Object?> payload = const {},
  }) => LogEvent(
    id: id,
    occurredAtUtc: at.toUtc(),
    mizanDay: mizanDayOf(at),
    hijri: hijriAt(at),
    tzName: loc.tzName,
    ref: ref,
    occurrenceKey: occurrenceKey,
    kind: kind,
    amount: amount,
    payload: payload,
  );
}
