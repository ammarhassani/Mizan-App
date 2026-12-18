import 'package:collection/collection.dart';
import 'package:timezone/timezone.dart' as tz;

import '../config.dart';
import '../core/civil_date.dart';
import '../core/time_window.dart';
import '../grace/state_periods.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/repeat.dart';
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
///
/// [freshStartAllowed] is false inside the novelty window (§6.16); dated
/// season cards are never held.
NowQueue buildNowQueue(
  tz.TZDateTime now,
  DayContext ctx, {
  bool freshStartAllowed = true,
}) {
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
  // Each axiom's spans today: its segments and breaks, joined.
  final spans = <(String, TimeWindow)>[];
  for (final (id, w) in [
    for (final s in axiomDay.segments) (s.axiomId, s.window),
    for (final b in axiomDay.breaks) (b.axiomId, b.window),
  ]..sort((a, b) => a.$2.start.compareTo(b.$2.start))) {
    final i = spans.lastIndexWhere((s) => s.$1 == id);
    if (i < 0 || w.start.isAfter(spans[i].$2.end)) {
      spans.add((id, w));
    } else if (w.end.isAfter(spans[i].$2.end)) {
      spans[i] = (id, TimeWindow(spans[i].$2.start, w.end));
    }
  }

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

  // R49: amounts over the item's period; a bare `done` counts 1. An entry
  // for one timed occurrence counts only what was logged [onKey].
  TodayEntry entry(
    Item item,
    String key,
    AnytimePeriod period, {
    bool onKey = false,
  }) {
    final from = switch (period) {
      AnytimePeriod.day => day,
      AnytimePeriod.week => weekStartOf(day, weekStart),
      AnytimePeriod.month => CivilDate(day.year, day.month, 1),
    };
    var logged = 0.0, anyDone = false;
    EventKind? answer;
    for (final e in events.forRef(ItemRef.item(item.id))) {
      if (e.mizanDay.compareTo(from) < 0 ||
          e.mizanDay.compareTo(day) > 0 ||
          (onKey && e.occurrenceKey != key)) {
        continue;
      }
      // A critical dose's `taken` counts as `done` (R64).
      final done = e.kind == EventKind.done || e.kind == EventKind.taken;
      if (done) anyDone = true;
      if (item.critical &&
          (e.kind == EventKind.doseSkipped || e.kind == EventKind.notSure)) {
        answer = e.kind;
      }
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
      // A habit by the one credit rule (R83), or one occurrence by its own
      // `done` (R5); R50: a task by a `done` today.
      done: switch (item.kind) {
        ItemKind.habit =>
          (onKey && anyDone) ||
              creditedOn(ctx.items[item.id]!, day, events, clock),
        ItemKind.task => anyDone,
        _ => target != null ? logged >= target : anyDone,
      },
      answer: anyDone ? null : answer,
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
            .any((e) => prayerLogDay(e) == day && _prayed.contains(e.kind))) {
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

  final occurrences = expandOccurrences(
    day,
    items: histories,
    clock: clock,
    events: events,
    weekStart: weekStart,
    travelling: road,
    coveredBySick: sick,
  );
  bool answered(String key) =>
      events.forOccurrence(key).any((e) => _answered.contains(e.kind));
  for (final o in occurrences) {
    final h = ctx.items[o.ref.id]!, item = h.at(day)!;
    final kind = item.kind, cov = coverage(item);
    if (cov == Coverage.hidden) continue;
    // R50: tasks without a time join only as picks or on their deadline.
    if (kind == ItemKind.task && o.anytime != null) continue;
    // Anytime items, and graduated habits (R48), live on Today's list.
    if (o.anytime != null ||
        (kind == ItemKind.habit && item.mode == ItemMode.graduated)) {
      (kind == ItemKind.intake ? intake : habits).add(
        entry(
          item,
          o.key,
          o.anytime ?? AnytimePeriod.day,
          onKey: o.anytime == null,
        ),
      );
      continue;
    }
    final card = NowCard.of(o, item, optional: cov == Coverage.optional);
    // REVIEW 19: a timed habit or intake whose window lies wholly inside one
    // axiom's span, not allowed during it, is on Today's list from that
    // span's start (an after-prayer one from the prayer), never a card. A
    // skip closes it.
    if (card.level.index > Ladder.timedTask.index) {
      final held = spans
          .where(
            (s) =>
                !item.allowedDuring.contains(s.$1) &&
                !o.start!.isBefore(s.$2.start) &&
                !o.end!.isAfter(s.$2.end),
          )
          .firstOrNull;
      if (held != null) {
        final from = o.timing is AfterEventTiming ? o.start! : held.$2.start;
        if (!now.isBefore(from) &&
            !events
                .forOccurrence(o.key)
                .any((e) => e.kind == EventKind.skipped)) {
          (kind == ItemKind.intake ? intake : habits).add(
            entry(item, o.key, AnytimePeriod.day, onKey: true),
          );
        }
        continue;
      }
    }
    // Critical intake stays until answered or the Mizan day ends, or until
    // a later dose of the item, come due, is answered. A counted day stops
    // prompting: a habit, or an intake whose amounts reach its target
    // (spec §6.7, R18).
    if (!open(o.start!, item.critical ? pd.nextFajr : o.end!) ||
        hidden(o.key, _answered) ||
        deferred(card.level, item.allowedDuring) ||
        occurrences.any(
          (x) =>
              x.ref == o.ref &&
              x.start != null &&
              x.start!.isAfter(o.start!) &&
              !now.isBefore(x.start!) &&
              answered(x.key),
        ) ||
        countedOn(h, day, events, clock)) {
      continue;
    }
    cards.add(card);
  }

  // Last night's night wird, unless it was credited or covered: offered
  // between Fajr and Dhuhr (Muslim 747). Not for an "n a week" one (due
  // every day until done) or a graduated one (never prompted).
  final missed = day.addDays(-1);
  final makeUps = [
    for (final h in histories)
      if (isLiveOn(h, day) &&
          makeUpOpen(h, missed, now, clock) &&
          h.at(missed)!.repeat is! TimesPerRepeat &&
          h.at(missed)!.mode != ItemMode.graduated &&
          isDueOn(
            h,
            missed,
            clock: clock,
            events: events,
            all: ctx.items,
            weekStart: weekStart,
          ) &&
          !creditedOn(h, missed, events, clock) &&
          coverageForItem(
                h.at(missed)!,
                missed,
                periods,
                clock,
                quranInExcused: settings.quranInExcused,
              ) ==
              Coverage.none &&
          coverage(h.at(day)!) != Coverage.hidden)
        MakeUp(ItemRef.item(h.id), missed),
  ];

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
        !taskDones(
          ctx.items[id]!,
          day,
          clock: clock,
          events: events,
          all: ctx.items,
          weekStart: weekStart,
        ).any((e) => e.mizanDay.compareTo(day) < 0);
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
      if (freshStartAllowed)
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
  // Its time stays an anchor; while a state hides prayers it is never named
  // (red line 10). Excused covers the day, so the next Fajr too.
  final unnamed =
      coverageForPrayer(next ?? PrayerId.fajr, day, periods, clock) ==
      Coverage.hidden;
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
            breakUntil: segment == null ? brk?.window.end : null,
          ),
    nextPrayer: unnamed ? null : next ?? PrayerId.fajr,
    nextPrayerAt: next == null ? pd.nextFajr : pd.start[next]!,
    // A gap of at least one missed day (§6.2).
    welcomeBack: lastDay != null && lastDay.compareTo(day.addDays(-1)) < 0,
    makeUps: makeUps,
  );
}
