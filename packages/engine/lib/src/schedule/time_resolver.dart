import 'package:timezone/timezone.dart' as tz;

import '../calendar/day_clock.dart';
import '../core/civil_date.dart';
import '../model/anchor.dart';
import '../model/timing.dart';
import '../prayer/prayer_day.dart';

/// Resolves TimeRefs to instants on one Mizan day (ruling R19): anchor+offset
/// on `prayerDay(D)`, re-resolved on `prayerDay(D+1)` when before the day start.
/// Axiom anchors come from [axiomAnchor] (null while the axioms themselves are
/// being computed).
final class TimeResolver {
  final DayClock clock;
  final CivilDate mizanDay;
  final bool travelling;
  final tz.TZDateTime? Function(AnchorRef) axiomAnchor;
  final PrayerDay pd, next;
  final tz.TZDateTime dayStart;

  TimeResolver(
    this.clock,
    this.mizanDay, {
    this.travelling = false,
    this.axiomAnchor = _none,
  }) : pd = clock.prayerDay(mizanDay),
       next = clock.prayerDay(mizanDay.addDays(1)),
       dayStart = clock.mizanDayWindow(mizanDay).start;

  static tz.TZDateTime? _none(AnchorRef _) => null;

  tz.TZDateTime? anchorAt(AnchorRef a, PrayerDay p) => switch (a) {
    PrayerStartAnchor(:final prayer) => p.start[prayer],
    PrayerEndAnchor(:final prayer) =>
      p.fullWindow(prayer, travelling: travelling).end,
    SunriseAnchor() => p.sunrise,
    AxiomStartAnchor() || AxiomEndAnchor() => axiomAnchor(a),
    // Only valid as an AfterEvent anchor, handled there.
    ItemDoneAnchor() => null,
  };

  /// The instant and the prayer day it resolved on.
  (tz.TZDateTime, PrayerDay)? anchored(AnchorRef a, Duration offset) {
    final t = anchorAt(a, pd)?.add(offset);
    if (t == null) return null;
    if (!t.isBefore(dayStart)) return (t, pd);
    return (anchorAt(a, next)!.add(offset), next);
  }

  tz.TZDateTime? resolve(TimeRef r) => switch (r) {
    ClockRef() => clock.resolveClock(mizanDay, r),
    AnchorOffsetRef(:final anchor, :final offset) => anchored(
      anchor,
      offset,
    )?.$1,
  };

  /// A window's ends; an anchored end at or before the start is the next one
  /// (Isha -> Fajr).
  (tz.TZDateTime?, tz.TZDateTime?) windowEnds(WindowTiming t) {
    final s = resolve(t.start);
    var e = resolve(t.end);
    final end = t.end;
    if (s != null && e != null && !e.isAfter(s) && end is AnchorOffsetRef) {
      e = anchorAt(end.anchor, next)?.add(end.offset);
    }
    return (s, e);
  }
}
