import 'package:timezone/timezone.dart' as tz;

import '../calendar/day_clock.dart';
import '../core/civil_date.dart';
import '../core/hijri.dart';
import '../core/time_window.dart';
import '../grace/state_periods.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import 'season_def.dart';

/// No fast on 1 Shawwal (Eid al-Fitr) or 10-13 Dhul Hijjah (Eid al-Adha and
/// Tashriq; Bukhari 1990, Muslim 1141).
bool fastForbidden(HijriDate h) =>
    (h.month == 10 && h.day == 1) ||
    (h.month == 12 && h.day >= 10 && h.day <= 13);

/// No new voluntary fasting from 16 Sha'ban to the month's end (Ibn Baz,
/// Majmu' 15/384 and fatwa 16823). A weekday fast card [c] (and its suhoor
/// card) for [target], Hijri [h], is held back unless the user already fasts
/// that weekday: its fast card logged done on at least 2 of the 28 Mizan
/// days before 16 Sha'ban (D5).
bool shabanGuarded(
  SeasonCardDef c,
  CivilDate target,
  HijriDate h, {
  required SeasonPack pack,
  required EffectiveEvents events,
}) {
  final t = c.trigger;
  if (!c.isFast || t is! WeekdayTrigger || h.month != 8 || h.day < 16) {
    return false;
  }
  final mid = target.addDays(16 - h.day);
  final from = mid.addDays(-28);
  final days = {
    for (final d in pack.cards)
      if (d case SeasonCardDef(
        isFast: true,
        night: false,
        trigger: WeekdayTrigger(:final weekday),
      ) when weekday == t.weekday)
        for (final e in events.forRef(ItemRef.season(d.id)))
          if (e.kind == EventKind.done &&
              e.mizanDay.compareTo(from) >= 0 &&
              e.mizanDay.compareTo(mid) < 0)
            e.mizanDay,
  };
  return days.length < 2;
}

final class SeasonCard {
  final String defId;
  final CivilDate mizanDay;

  /// The Hijri date the card is about (the next day for night cards).
  final HijriDate hijri;
  final tz.TZDateTime visibleFrom, visibleUntil;
  final bool isFast, optional, scholarsDiffer;
  const SeasonCard({
    required this.defId,
    required this.mizanDay,
    required this.hijri,
    required this.visibleFrom,
    required this.visibleUntil,
    this.isFast = false,
    this.optional = false,
    this.scholarsDiffer = false,
  });
}

bool _matches(SeasonTrigger t, CivilDate day, HijriDate h) => switch (t) {
  WeekdayTrigger(:final weekday) => day.weekday == weekday,
  HijriDaysTrigger(:final month, :final days) =>
    (month == null || month == h.month) && days.contains(h.day),
  HijriMonthTrigger(:final month) => h.month == month,
};

List<SeasonCard> seasonCardsFor(
  CivilDate mizanDay, {
  required SeasonPack pack,
  required DayClock clock,
  required List<StatePeriod> periods,
  required EffectiveEvents events,
}) {
  final pd = clock.prayerDay(mizanDay);
  final quranInExcused = clock.settings.quranInExcused;
  // Whether [c] shows for [target] (Hijri date [h]), past every guard.
  bool applies(SeasonCardDef c, CivilDate target, HijriDate h) {
    if (!_matches(c.trigger, target, h)) return false;
    // Tagged cards hide while excused like items (R81).
    if ((c.tags.contains(kTagPrayer) ||
            quranInExcused && c.tags.contains(kTagQuran)) &&
        excusedOn(target, periods, clock)) {
      return false;
    }
    if (c.isFast &&
        (fastForbidden(h) ||
            shabanGuarded(c, target, h, pack: pack, events: events) ||
            coverageForFastCard(target, periods, clock) == Coverage.hidden)) {
      return false;
    }
    final max = c.maxCompletionsInWindow;
    if (max == null) return true;
    final done = events
        .forRef(ItemRef.season(c.id))
        .where((e) => e.kind == EventKind.done)
        .where((e) {
          final eh = clock.hijriDaytime(e.mizanDay);
          return eh.year == h.year && eh.month == h.month;
        })
        .length;
    return done < max;
  }

  final out = <SeasonCard>[];
  for (final c in pack.cards) {
    final target = c.night ? mizanDay.addDays(1) : mizanDay;
    final h = clock.hijriDaytime(target);
    if (!applies(c, target, h)) continue;
    // Ramadan's obligatory fast makes a voluntary-fast intention card wrong;
    // before any other fast, suhoor still serves (R86).
    if (c.night && c.isFast && h.isRamadan) continue;
    final optional =
        c.isFast &&
        coverageForFastCard(target, periods, clock) == Coverage.optional;
    out.add(
      SeasonCard(
        defId: c.id,
        mizanDay: mizanDay,
        hijri: h,
        visibleFrom: c.night
            ? pd.start[PrayerId.maghrib]!
            : pd.start[PrayerId.fajr]!,
        visibleUntil: c.untilMaghrib
            ? pd.start[PrayerId.maghrib]!
            : pd.nextFajr,
        isFast: c.isFast,
        optional: optional,
        scholarsDiffer: c.scholarsDiffer,
      ),
    );
  }
  // One fast card per target day: highest layer wins, ties by id (§6.11).
  final layerOf = {for (final c in pack.cards) c.id: c};
  for (final night in [false, true]) {
    final fasts = out
        .where((c) => c.isFast && layerOf[c.defId]!.night == night)
        .toList();
    if (fasts.length < 2) continue;
    fasts.sort((a, b) {
      final l = layerOf[b.defId]!.layer.index - layerOf[a.defId]!.layer.index;
      return l != 0 ? l : a.defId.compareTo(b.defId);
    });
    out.removeWhere((c) => fasts.skip(1).contains(c));
  }
  return out..sort((a, b) {
    final v = a.visibleFrom.compareTo(b.visibleFrom);
    return v != 0 ? v : a.defId.compareTo(b.defId);
  });
}

const _credit = {
  EventKind.done,
  EventKind.partial,
  EventKind.amountAdded,
  EventKind.madeUp,
};

/// No habit credit in the 7 Mizan days before [today], but some earlier,
/// and no state period (excused, sick, travelling) in those 7 days (R82).
bool isLapsed(
  EffectiveEvents e,
  CivilDate today, {
  required List<StatePeriod> periods,
  required DayClock clock,
  required Set<String> habitIds,
}) {
  final from = today.addDays(-7);
  final week = TimeWindow(
    clock.mizanDayWindow(from).start,
    clock.mizanDayWindow(today).start,
  );
  if (periods.any((p) => p.overlaps(week))) return false;
  final credits = e.events.where(
    (x) =>
        _credit.contains(x.kind) &&
        x.ref.type == RefType.item &&
        habitIds.contains(x.ref.id) &&
        x.mizanDay.compareTo(today) < 0,
  );
  return credits.isNotEmpty &&
      credits.every((x) => x.mizanDay.compareTo(from) < 0);
}

/// "Fresh start" on Hijri day 1 for lapsed users only.
SeasonCard? freshStartCard(
  CivilDate mizanDay, {
  required DayClock clock,
  required EffectiveEvents events,
  required List<StatePeriod> periods,
  required Set<String> habitIds,
}) {
  final h = clock.hijriDaytime(mizanDay);
  if (h.day != 1 ||
      !isLapsed(
        events,
        mizanDay,
        periods: periods,
        clock: clock,
        habitIds: habitIds,
      )) {
    return null;
  }
  final pd = clock.prayerDay(mizanDay);
  return SeasonCard(
    defId: 'fresh_start',
    mizanDay: mizanDay,
    hijri: h,
    visibleFrom: pd.start[PrayerId.fajr]!,
    visibleUntil: pd.nextFajr,
  );
}
