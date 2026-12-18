import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/l10n_ext.dart' show prayerWord;
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/digits.dart';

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
    this.answer,
    this.occurrence,
    this.itemId,
  });
  final Object id;
  final tz.TZDateTime at;
  final String name;
  final MizanKind? kind;

  /// Where a span ends, in words: "until Maghrib", "until 11:00".
  final String? until;

  /// Done by the engine's counted-day rule, as Now counts it.
  final bool done;

  /// A dose answered without being taken: Skipped or Not sure. Neutral.
  final EventKind? answer;

  /// The item occurrence this line is; null for a commitment's piece or a
  /// marker.
  final Occurrence? occurrence;

  /// The item, or the commitment a piece is of; null for a marker.
  final String? itemId;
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
const _doseAnswers = {EventKind.doseSkipped, EventKind.notSure};
const _weekdays = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];

String weekdayWord(AppLocalizations l, CivilDate d) =>
    l.weekday(_weekdays[d.weekday - 1]);

/// "Monday 14 December", [n] writing the numbers; with [year], "Monday 14
/// December 2025".
String dateWords(
  AppLocalizations l,
  CivilDate d,
  String Function(Object) n, {
  bool year = false,
}) {
  final (w, m) = (weekdayWord(l, d), l.monthName(_months[d.month - 1]));
  return year
      ? l.dayDateYear(w, n(d.day), m, n(d.year))
      : l.dayDate(w, n(d.day), m);
}

/// [t] moved by [by]: every time in it, a clock time round the clock, an
/// anchor's offset along with it. The anchors stay: "after Asr" stays after
/// Asr, later.
Timing shifted(Timing t, Duration by) {
  TimeRef ref(TimeRef r) => switch (r) {
    ClockRef(:final hour, :final minute) => () {
      final m = (hour * 60 + minute + by.inMinutes) % (24 * 60);
      return ClockRef(m ~/ 60, m % 60);
    }(),
    AnchorOffsetRef(:final anchor, :final offset) => AnchorOffsetRef(
      anchor,
      offset + by,
    ),
  };
  return switch (t) {
    AnytimeTiming() => t,
    FixedTiming(:final at, :final duration) => FixedTiming(
      ref(at),
      duration: duration,
    ),
    WindowTiming(:final start, :final end) => WindowTiming(
      ref(start),
      ref(end),
    ),
    AfterEventTiming(:final anchor, :final offset, :final deadline) =>
      AfterEventTiming(
        anchor,
        offset: offset + by,
        deadline: deadline == null ? null : ref(deadline),
      ),
  };
}

/// Plans the day of [ctx] from the same engine inputs the Now queue uses.
/// Prayers combine only on the road at [now], never while staying in a city
/// (fiqh D2). Anytime items are left to Today's list. Numbers are written
/// in Arabic-Indic digits with [arabicDigits]. Pure: no widgets.
DayPlan planDay(
  DayContext ctx, {
  required tz.TZDateTime now,
  required AppLocalizations l10n,
  bool arabicDigits = false,
}) {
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

  String name(String id) => ctx.items[id]?.at(today)?.name ?? id;
  String hm(DateTime t) => formatDigits(
    '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}',
    arabic: arabicDigits,
  );
  // "until Maghrib" / "until Fajr" when an end is a prayer, else the time;
  // an excused prayer is never named (red line 10).
  String until(tz.TZDateTime end) {
    final p = pd.nextFajr.isAtSameMomentAs(end)
        ? PrayerId.fajr
        : PrayerId.values
              .where((p) => pd.start[p]!.isAtSameMomentAs(end))
              .firstOrNull;
    return l10n.untilTime(
      p == null || excused(p) ? hm(end) : prayerWord(l10n, p),
    );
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
        itemId: seg.axiomId,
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
    final h = ctx.items[o.ref.id]!, item = h.at(today)!;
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
    // Its own done, or the day counted by the engine's one rule (a habit's
    // credit, amounts reaching a target), as Now has it.
    final logs = events.forOccurrence(o.key);
    final done =
        logs.any((e) => _done.contains(e.kind)) ||
        countedOn(h, today, events, clock);
    add(
      DayLine(
        o.key,
        own,
        item.name,
        kind: switch (item.kind) {
          ItemKind.task => MizanKind.task,
          ItemKind.habit => MizanKind.habit,
          _ => MizanKind.intake,
        },
        until: span ? until(end) : null,
        done: done,
        answer: done
            ? null
            : logs.where((e) => _doseAnswers.contains(e.kind)).lastOrNull?.kind,
        occurrence: o,
        itemId: o.ref.id,
      ),
    );
  }

  // The two chosen ends (fiqh D1, D9), named only here; and after midnight
  // the night is still this Mizan day.
  for (final (id, end, words) in [
    if (!excused(PrayerId.asr)) ('asrEnd', pd.asrChosenEnd, l10n.asrChosenEnds),
    if (!excused(PrayerId.isha)) ('ishaEnd', pd.midnight, l10n.ishaChosenEnds),
  ]) {
    if (end == null) continue;
    plan.chosenEnds.add(end);
    add(DayLine(id, end, words));
  }
  final next = today.addDays(1);
  final civil = tz.TZDateTime(clock.loc.zone, next.year, next.month, next.day);
  if (day.contains(civil)) {
    add(DayLine('stillDay', civil, l10n.stillDay(weekdayWord(l10n, today))));
  }
  return plan;
}
