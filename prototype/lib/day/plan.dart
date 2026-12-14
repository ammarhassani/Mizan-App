import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../strings.dart';
import '../tokens.dart';

/// One line of the day: an item, or a piece of a commitment, at its own
/// time; or, with no [kind], a quiet marker (a chosen time ending).
class DayLine {
  const DayLine(
    this.id,
    this.at,
    this.name, {
    this.kind,
    this.until,
    this.done = false,
  });
  final Object id;
  final tz.TZDateTime at;
  final String name;
  final MizanKind? kind;

  /// Where a span ends, in words: "until Maghrib", "until 11:00".
  final String? until;
  final bool done;
}

/// The stretch of the day from one prayer (or sunrise) to the next, and
/// what falls in it. On an excused day a prayer is [neutral]: its time
/// only, no name (spec §6.9.1, red line 10).
class DayPeriod {
  DayPeriod(this.at, {this.prayer, this.neutral = false});
  final tz.TZDateTime at;

  /// Null for the sunrise period.
  final PrayerId? prayer;
  final bool neutral;
  final lines = <DayLine>[];

  Object get id => prayer ?? 'sunrise';
}

/// The Mizan day of a [DayContext], Fajr to the next Fajr (spec §6.3), as
/// periods: Fajr, sunrise, Dhuhr, Asr, Maghrib, and the night from Isha
/// until Fajr as one.
class DayPlan {
  DayPlan(this.prayers, this.periods);
  final PrayerDay prayers;
  final List<DayPeriod> periods;

  /// Where Asr's and Isha's chosen times end, unless excused.
  final chosenEnds = <tz.TZDateTime>[];

  /// The occurrences due anytime today: Today's list's, not the day's lines.
  final anytime = <String>{};

  /// The period [t] falls in.
  DayPeriod periodAt(DateTime t) =>
      periods.lastWhere((p) => !t.isBefore(p.at), orElse: () => periods.first);
}

const _done = {EventKind.done, EventKind.taken};

/// Plans the day of [ctx] from the same engine inputs the Now queue uses.
/// Prayers combine only on the road at [now], never while staying in a city
/// (fiqh D2). Anytime items are left to Today's list. Pure: no widgets.
DayPlan planDay(DayContext ctx, {required S s, required tz.TZDateTime now}) {
  final clock = ctx.clock, today = ctx.mizanDay, events = ctx.events;
  final pd = clock.prayerDay(today), day = clock.mizanDayWindow(today);
  final histories = ctx.items.values;
  final states = statePeriodsFrom(events);
  final travelling = onTheRoad(now, states);
  final sick = sickAxiomIds(today, histories, states, clock);
  final weekStart = clock.settings.weekStart;
  bool excused(PrayerId p) =>
      coverageForPrayer(p, today, states, clock) == Coverage.hidden;

  final periods = [
    for (final p in PrayerId.values) ...[
      DayPeriod(pd.start[p]!, prayer: p, neutral: excused(p)),
      if (p == PrayerId.fajr) DayPeriod(pd.sunrise),
    ],
  ];
  final plan = DayPlan(pd, periods);
  // In time order, and in the order added at the same minute.
  void add(DayLine l) {
    final lines = plan.periodAt(l.at).lines;
    final i = lines.indexWhere((x) => x.at.isAfter(l.at));
    i < 0 ? lines.add(l) : lines.insert(i, l);
  }

  String name(String id) => s.item(id, ctx.items[id]?.at(today)?.name ?? id);
  // "until Maghrib" / "until Fajr" when an end is a prayer, else the time.
  String until(tz.TZDateTime end) {
    final p = pd.nextFajr.isAtSameMomentAs(end)
        ? PrayerId.fajr
        : PrayerId.values
              .where((p) => pd.start[p]!.isAtSameMomentAs(end))
              .firstOrNull;
    return p == null ? s.until(end) : s.untilPrayer(p);
  }

  // A commitment parted by prayer breaks: one line per piece, each in the
  // period it starts in, so the prayer falls between them.
  final axioms = axiomDayFor(
    today,
    axioms: histories.where((h) => h.at(today)?.kind == ItemKind.axiom),
    clock: clock,
    events: events,
    coveredBySick: sick,
    weekStart: weekStart,
    travelling: travelling,
  );
  for (final seg in axioms.segments) {
    final w = seg.window;
    if (!day.contains(w.start)) continue;
    add(
      DayLine(
        w,
        w.start,
        name(seg.axiomId),
        kind: MizanKind.axiom,
        until: until(w.end.isAfter(day.end) ? day.end : w.end),
      ),
    );
  }

  for (final o in expandOccurrences(
    today,
    items: histories,
    clock: clock,
    events: events,
    weekStart: weekStart,
    travelling: travelling,
    coveredBySick: sick,
  )) {
    final item = ctx.items[o.ref.id]!.at(today)!;
    final (start, end, timing) = (o.start, o.end, o.timing);
    if (timing is AnytimeTiming) plan.anytime.add(o.key);
    if (start == null ||
        end == null ||
        coverageForItem(
              item,
              today,
              states,
              clock,
              quranInExcused: clock.settings.quranInExcused,
            ) ==
            Coverage.hidden) {
      continue; // anytime: Today's list
    }
    // The item's own time: the engine starts a fixed item early by its
    // reminder lead and, with no duration, ends it late by grace.
    final own = timing is FixedTiming
        ? start.add(item.reminderLead ?? Duration.zero)
        : start;
    if (!day.contains(own)) continue;
    // A fixed moment has no span; a window or "after X" says where it ends.
    final span = timing is! FixedTiming || timing.duration != null;
    add(
      DayLine(
        o.key,
        own,
        name(item.id),
        kind: switch (item.kind) {
          ItemKind.task => MizanKind.task,
          ItemKind.habit => MizanKind.habit,
          _ => MizanKind.intake,
        },
        until: span ? until(end) : null,
        done: events.forOccurrence(o.key).any((e) => _done.contains(e.kind)),
      ),
    );
  }

  // The two chosen ends (fiqh D1, D9), named only here; and after midnight
  // the night is still this Mizan day.
  for (final (id, end, words) in [
    if (!excused(PrayerId.asr)) ('asrEnd', pd.asrChosenEnd, s.asrChosenEnds),
    if (!excused(PrayerId.isha)) ('ishaEnd', pd.midnight, s.ishaChosenEnds),
  ]) {
    if (end == null) continue;
    plan.chosenEnds.add(end);
    add(DayLine(id, end, words));
  }
  final next = today.addDays(1);
  final civil = tz.TZDateTime(clock.loc.zone, next.year, next.month, next.day);
  if (day.contains(civil)) add(DayLine('stillDay', civil, s.stillDay(today)));
  return plan;
}
