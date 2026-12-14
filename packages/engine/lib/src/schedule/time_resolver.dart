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
  /// (Isha -> Fajr), unless the window [crossed]: then the end is null.
  (tz.TZDateTime?, tz.TZDateTime?) windowEnds(WindowTiming t) {
    final s = resolve(t.start);
    var e = resolve(t.end);
    final end = t.end;
    if (s != null && e != null && !e.isAfter(s) && end is AnchorOffsetRef) {
      e = crossed(t) ? null : anchorAt(end.anchor, next)?.add(end.offset);
    }
    return (s, e);
  }

  /// Whether [t]'s ends cross today: the end comes at or before the start
  /// though its anchor is not earlier in the prayer day (Fajr, sunrise,
  /// Dhuhr, Asr, Maghrib, Isha) and the start stayed on today's prayer day.
  /// Far north in winter Duha's "sunrise + 30" passes "Dhuhr − 30"; that is
  /// no Duha today, not a window through the night to tomorrow's.
  bool crossed(WindowTiming t) {
    final (start, end) = (t.start, t.end);
    if (start is! AnchorOffsetRef || end is! AnchorOffsetRef) return false;
    final a = _order(start.anchor), b = _order(end.anchor);
    if (a == null || b == null || b < a) return false;
    final s = anchored(start.anchor, start.offset);
    final e = resolve(end);
    return s != null && identical(s.$2, pd) && e != null && !e.isAfter(s.$1);
  }
}

/// An event payload's 'H:MM' as a clock time; null when it is not one.
ClockRef? clockRefOf(Object? v) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch('$v');
  return m == null ? null : ClockRef(int.parse(m[1]!), int.parse(m[2]!));
}

/// [a]'s place in the prayer day; a prayer's end is just before the next
/// prayer. Null for axiom and item anchors.
int? _order(AnchorRef a) => switch (a) {
  PrayerStartAnchor(:final prayer) => 2 * prayer.index,
  SunriseAnchor() => 1,
  PrayerEndAnchor(:final prayer) => 2 * prayer.index + 1,
  _ => null,
};
