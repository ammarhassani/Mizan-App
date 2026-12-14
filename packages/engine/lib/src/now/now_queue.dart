import 'package:collection/collection.dart';
import 'package:timezone/timezone.dart' as tz;

import '../config.dart';
import '../core/civil_date.dart';
import '../grace/state_periods.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/timing.dart';
import '../schedule/axioms.dart';
import '../schedule/occurrences.dart';
import '../schedule/repeat_eval.dart';
import '../seasons/season_cards.dart';
import 'day_context.dart';
import 'now_types.dart';

const _prayed = {EventKind.done, EventKind.madeUp, EventKind.acknowledged};
const _answered = {
  EventKind.done,
  EventKind.skipped,
  EventKind.taken,
  EventKind.doseSkipped,
  EventKind.notSure,
};

/// The Now screen at [now]: cards by the priority ladder, Today's list, the
/// axiom banner and what comes next (spec §6.1.4, §6.2, §6.5, §6.11, §6.12).
NowQueue buildNowQueue(tz.TZDateTime now, DayContext ctx) {
  final DayContext(:clock, mizanDay: day, :events) = ctx;
  assert(day == clock.mizanDayOf(now), 'ctx.mizanDay must be the day of now');
  final settings = clock.settings;
  final histories = ctx.items.values;
  final periods = statePeriodsFrom(events);
  final road = onTheRoad(now, periods);
  final sick = sickAxiomIds(day, histories, periods, clock);
  final weekStart = settings.weekStart;
  final pd = clock.prayerDay(day);
  final axiomDay = axiomDayFor(
    day,
    axioms: histories.where((h) => h.at(day)?.kind == ItemKind.axiom),
    clock: clock,
    events: events,
    coveredBySick: sick,
    weekStart: weekStart,
    travelling: road,
  );
  // A prayer break is part of its axiom (R56).
  final segment = axiomDay.segmentAt(now), brk = axiomDay.breakAt(now);
  final axiomId = segment?.axiomId ?? brk?.axiomId;

  bool open(tz.TZDateTime start, tz.TZDateTime end) =>
      !now.isBefore(start) && now.isBefore(end);
  bool hidden(String key, Set<EventKind> answered) => events
      .forOccurrence(key)
      .any(
        (e) =>
            answered.contains(e.kind) ||
            (e.kind == EventKind.snoozed &&
                !now.isBefore(e.occurredAtUtc) &&
                now.isBefore(e.occurredAtUtc.add(kSnooze))),
      );
  // During an axiom (breaks included) only levels 1-3 and allowed items
  // show; the rest reappear at the axiom's end or (window closed) never do.
  bool deferred(Ladder level, Set<String> allowed) =>
      axiomId != null &&
      level.index > Ladder.timedTask.index &&
      !allowed.contains(axiomId);
  Coverage coverage(Item item) => coverageForItem(
    item,
    day,
    periods,
    clock,
    quranInExcused: settings.quranInExcused,
  );

  // R49: amounts over the item's period; a bare `done` counts 1.
  TodayEntry entry(Item item, String key, AnytimePeriod period) {
    final from = switch (period) {
      AnytimePeriod.day => day,
      AnytimePeriod.week => weekStartOf(day, weekStart),
      AnytimePeriod.month => CivilDate(day.year, day.month, 1),
    };
    var logged = 0.0, anyDone = false;
    for (final e in events.forRef(ItemRef.item(item.id))) {
      if (e.mizanDay.compareTo(from) < 0 || e.mizanDay.compareTo(day) > 0) {
        continue;
      }
      // A critical dose's `taken` counts as `done` (R64).
      final done = e.kind == EventKind.done || e.kind == EventKind.taken;
      if (done) anyDone = true;
      if (done ||
          e.kind == EventKind.amountAdded ||
          e.kind == EventKind.partial) {
        logged += e.amount ?? (done ? 1 : 0);
      }
    }
    final target = item.target;
    return TodayEntry(
      ref: ItemRef.item(item.id),
      occurrenceKey: key,
      logged: logged,
      target: target,
      // A habit by the one credit rule (R83); R50: a task by a `done` today.
      done: switch (item.kind) {
        ItemKind.habit => creditedOn(ctx.items[item.id]!, day, events, clock),
        ItemKind.task => anyDone,
        _ => target != null ? logged >= target : anyDone,
      },
    );
  }

  final cards = <NowCard>[];
  final intake = <TodayEntry>[], habits = <TodayEntry>[];

  for (final p in PrayerId.values) {
    final w = pd.window(p, travelling: road);
    final ref = ItemRef.prayer(p);
    // Past its chosen end (Isha after midnight, Asr after twice the shadow)
    // the prayer is still owed: the card stays until its whole time ends, its
    // deadline passed, like critical intake past its window (D1, D9).
    if (!pd.fullWindow(p, travelling: road).contains(now) ||
        coverageForPrayer(p, day, periods, clock) == Coverage.hidden ||
        events
            .forRef(ref)
            .any((e) => e.mizanDay == day && _prayed.contains(e.kind))) {
      continue;
    }
    // On the road there is no Jumu'ah; staying in a city there is (D2).
    final jumuah =
        p == PrayerId.dhuhr && pd.isFriday && !settings.jumuahAsDhuhr && !road;
    cards.add(
      NowCard(
        level: Ladder.prayer,
        ref: ref,
        occurrenceKey: occurrenceKey(ref, day, 0),
        start: w.start,
        deadline: w.end,
        isJumuah: jumuah,
        // Shown as "2 rak'ahs" (D3); Jumu'ah is two already.
        shortened:
            !jumuah &&
            p != PrayerId.fajr &&
            p != PrayerId.maghrib &&
            shortensAt(now, periods, settings.travelStayRule),
        acknowledgeOnly: !settings.logPrayers,
      ),
    );
  }

  for (final o in expandOccurrences(
    day,
    items: histories,
    clock: clock,
    events: events,
    weekStart: weekStart,
    travelling: road,
    coveredBySick: sick,
  )) {
    final item = ctx.items[o.ref.id]!.at(day)!;
    final kind = item.kind, cov = coverage(item);
    if (cov == Coverage.hidden) continue;
    // R50: tasks without a time join only as picks or on their deadline.
    if (kind == ItemKind.task && o.anytime != null) continue;
    // Anytime items, and graduated habits (R48), live on Today's list.
    if (o.anytime != null ||
        (kind == ItemKind.habit && item.mode == ItemMode.graduated)) {
      (kind == ItemKind.intake ? intake : habits).add(
        entry(item, o.key, o.anytime ?? AnytimePeriod.day),
      );
      continue;
    }
    final level = item.critical
        ? Ladder.criticalIntake
        : switch (kind) {
            ItemKind.task => Ladder.timedTask,
            ItemKind.habit => Ladder.timedHabit,
            _ => Ladder.timedIntake,
          };
    // Critical intake stays until answered or the Mizan day ends.
    if (!open(o.start!, item.critical ? pd.nextFajr : o.end!) ||
        hidden(o.key, _answered) ||
        deferred(level, item.allowedDuring)) {
      continue;
    }
    cards.add(
      NowCard(
        level: level,
        ref: o.ref,
        occurrenceKey: o.key,
        start: o.start,
        deadline: o.end,
        optional: cov == Coverage.optional,
      ),
    );
  }

  // Tasks: picks (capped, in pick order) plus open tasks due by today.
  bool untimedTask(String id) {
    final h = ctx.items[id], item = h?.at(day);
    return item != null &&
        item.kind == ItemKind.task &&
        item.timings.first is AnytimeTiming &&
        isLiveOn(h!, day) &&
        coverage(item) != Coverage.hidden;
  }

  final picked = <String>[];
  for (final e in events.onDay(day)) {
    if (e.kind == EventKind.taskPicked && !picked.contains(e.ref.id)) {
      picked.add(e.ref.id);
    } else if (e.kind == EventKind.taskUnpicked) {
      picked.remove(e.ref.id);
    }
  }
  final picks = picked.where(untimedTask).take(kTaskPicksPerDay).toList();
  final due = ctx.items.keys.where((id) {
    final deadline = ctx.items[id]!.at(day)?.deadline;
    return deadline != null &&
        deadline.compareTo(day) <= 0 &&
        !picks.contains(id) &&
        untimedTask(id) &&
        !events
            .forRef(ItemRef.item(id))
            .any(
              (e) => e.kind == EventKind.done && e.mizanDay.compareTo(day) < 0,
            );
  }).toList()..sort();
  final tasks = [
    for (final id in [...picks, ...due])
      entry(
        ctx.items[id]!.at(day)!,
        occurrenceKey(ItemRef.item(id), day, 0),
        AnytimePeriod.day,
      ),
  ];

  // Season cards (+ fresh start) replace, not stack (§6.11).
  final habitIds = {
    for (final h in histories)
      if (h.at(day)?.kind == ItemKind.habit) h.id,
  };
  final seasonCards = [
    for (final s in [
      ...seasonCardsFor(
        day,
        pack: ctx.seasons,
        clock: clock,
        periods: periods,
        events: events,
      ),
      ?freshStartCard(
        day,
        clock: clock,
        events: events,
        periods: periods,
        habitIds: habitIds,
      ),
    ])
      if (open(s.visibleFrom, s.visibleUntil) &&
          !hidden(occurrenceKey(ItemRef.season(s.defId), day, 0), const {
            EventKind.done,
            EventKind.skipped,
          }) &&
          !deferred(Ladder.season, const {}))
        NowCard(
          level: Ladder.season,
          ref: ItemRef.season(s.defId),
          occurrenceKey: occurrenceKey(ItemRef.season(s.defId), day, 0),
          start: s.visibleFrom,
          deadline: s.visibleUntil,
          optional: s.optional,
        ),
  ];

  int byLadder(NowCard a, NowCard b) {
    if (a.level != b.level) return a.level.index - b.level.index;
    // Combined prayers are prayed in order (R63).
    if (a.level == Ladder.prayer) {
      final p =
          PrayerId.values.byName(a.ref.id).index -
          PrayerId.values.byName(b.ref.id).index;
      if (p != 0) return p;
    }
    final x = a.deadline, y = b.deadline;
    if (x != y) {
      if (x == null) return 1;
      if (y == null) return -1;
      return x.compareTo(y);
    }
    return a.occurrenceKey.compareTo(b.occurrenceKey);
  }

  cards.sort(byLadder);
  if (cards.length >= kSeasonReplaceThreshold) {
    for (final _ in seasonCards) {
      // Sorted, so the last timed habit has the latest deadline. None left:
      // the season card is still added (R52).
      final i = cards.lastIndexWhere((c) => c.level == Ladder.timedHabit);
      if (i < 0) break;
      final h = cards.removeAt(i);
      habits.add(
        entry(
          ctx.items[h.ref.id]!.at(day)!,
          h.occurrenceKey,
          AnytimePeriod.day,
        ),
      );
    }
  }
  cards
    ..addAll(seasonCards)
    ..sort(byLadder);

  final next = PrayerId.values
      .where((p) => pd.start[p]!.isAfter(now))
      .firstOrNull;
  final lastDay = events.events.map((e) => e.mizanDay).maxOrNull;
  return NowQueue(
    cards: cards,
    todaysList: TodaysList(intake: intake, habits: habits, tasks: tasks),
    banner: axiomId == null
        ? null
        : AxiomBanner(
            axiomId,
            until: axiomDay.endOf(axiomId)!,
            pausedFor: segment == null ? brk?.prayer : null,
          ),
    nextPrayer: next ?? PrayerId.fajr,
    nextPrayerAt: next == null ? pd.nextFajr : pd.start[next]!,
    // A gap of at least one missed day (§6.2).
    welcomeBack: lastDay != null && lastDay.compareTo(day.addDays(-1)) < 0,
  );
}
