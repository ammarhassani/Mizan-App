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

/// Card levels in priority order (spec §6.1.4). The axiom is a banner and
/// Today's list a separate field.
enum Ladder {
  prayer,
  criticalIntake,
  timedTask,
  timedHabit,
  timedIntake,
  season,
}

final class NowCard {
  final Ladder level;
  final ItemRef ref;
  final String occurrenceKey;
  final tz.TZDateTime? start, deadline;
  final bool optional, isJumuah;

  /// A prayer card when prayers are anchors only (no logging).
  final bool acknowledgeOnly;

  const NowCard({
    required this.level,
    required this.ref,
    required this.occurrenceKey,
    this.start,
    this.deadline,
    this.optional = false,
    this.isJumuah = false,
    this.acknowledgeOnly = false,
  });

  @override
  bool operator ==(Object other) =>
      other is NowCard &&
      other.level == level &&
      other.ref == ref &&
      other.occurrenceKey == occurrenceKey &&
      other.start == start &&
      other.deadline == deadline &&
      other.optional == optional &&
      other.isJumuah == isJumuah &&
      other.acknowledgeOnly == acknowledgeOnly;
  @override
  int get hashCode => Object.hash(
    level,
    ref,
    occurrenceKey,
    start,
    deadline,
    optional,
    isJumuah,
    acknowledgeOnly,
  );
  @override
  String toString() =>
      'NowCard(${level.name} $occurrenceKey $start..$deadline'
      '${optional ? ', optional' : ''}${isJumuah ? ', jumuah' : ''}'
      '${acknowledgeOnly ? ', acknowledgeOnly' : ''})';
}

final class TodayEntry {
  final ItemRef ref;
  final String occurrenceKey;
  final double logged;
  final double? target;
  final bool done;

  const TodayEntry({
    required this.ref,
    required this.occurrenceKey,
    required this.logged,
    this.target,
    required this.done,
  });

  @override
  bool operator ==(Object other) =>
      other is TodayEntry &&
      other.ref == ref &&
      other.occurrenceKey == occurrenceKey &&
      other.logged == logged &&
      other.target == target &&
      other.done == done;
  @override
  int get hashCode => Object.hash(ref, occurrenceKey, logged, target, done);
  @override
  String toString() =>
      'TodayEntry($occurrenceKey $logged/${target ?? '-'}'
      '${done ? ', done' : ''})';
}

const _list = ListEquality<TodayEntry>();

/// The one card holding every anytime item due today.
final class TodaysList {
  final List<TodayEntry> intake, habits, tasks;
  const TodaysList({
    this.intake = const [],
    this.habits = const [],
    this.tasks = const [],
  });

  int get openCount =>
      [...intake, ...habits, ...tasks].where((e) => !e.done).length;

  @override
  bool operator ==(Object other) =>
      other is TodaysList &&
      _list.equals(other.intake, intake) &&
      _list.equals(other.habits, habits) &&
      _list.equals(other.tasks, tasks);
  @override
  int get hashCode =>
      Object.hash(_list.hash(intake), _list.hash(habits), _list.hash(tasks));
  @override
  String toString() =>
      'TodaysList(intake: $intake, habits: $habits, '
      'tasks: $tasks)';
}

/// "At work until 16:00" / "Work · paused for Dhuhr".
final class AxiomBanner {
  final String axiomId;
  final tz.TZDateTime until;
  final PrayerId? pausedFor;
  const AxiomBanner(this.axiomId, {required this.until, this.pausedFor});

  @override
  bool operator ==(Object other) =>
      other is AxiomBanner &&
      other.axiomId == axiomId &&
      other.until == until &&
      other.pausedFor == pausedFor;
  @override
  int get hashCode => Object.hash(axiomId, until, pausedFor);
  @override
  String toString() =>
      'AxiomBanner($axiomId until $until'
      '${pausedFor == null ? '' : ', paused for ${pausedFor!.name}'})';
}

final class NowQueue {
  final List<NowCard> cards;
  final TodaysList todaysList;
  final AxiomBanner? banner;
  final PrayerId nextPrayer;
  final tz.TZDateTime nextPrayerAt;
  final bool welcomeBack;

  const NowQueue({
    required this.cards,
    required this.todaysList,
    this.banner,
    required this.nextPrayer,
    required this.nextPrayerAt,
    this.welcomeBack = false,
  });

  /// "Done until Maghrib": nothing timed is due.
  bool get showEndCard => cards.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is NowQueue &&
      const ListEquality<NowCard>().equals(other.cards, cards) &&
      other.todaysList == todaysList &&
      other.banner == banner &&
      other.nextPrayer == nextPrayer &&
      other.nextPrayerAt == nextPrayerAt &&
      other.welcomeBack == welcomeBack;
  @override
  int get hashCode => Object.hash(
    const ListEquality<NowCard>().hash(cards),
    todaysList,
    banner,
    nextPrayer,
    nextPrayerAt,
    welcomeBack,
  );
  @override
  String toString() =>
      'NowQueue($cards, $todaysList, banner: $banner, '
      'next: ${nextPrayer.name} $nextPrayerAt'
      '${welcomeBack ? ', welcomeBack' : ''})';
}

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
  final DayContext(:clock, mizanDay: day, :events, :settings) = ctx;
  assert(day == clock.mizanDayOf(now), 'ctx.mizanDay must be the day of now');
  final histories = ctx.items.values;
  final periods = statePeriodsFrom(events);
  final travelling = isTravelling(now, periods);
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
    travelling: travelling,
  );
  final segment = axiomDay.segmentAt(now);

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
  // During an axiom segment only levels 1-3 and allowed items show; the rest
  // either reappear at the axiom's end or (window closed by then) never do.
  bool deferred(Ladder level, Set<String> allowed) =>
      segment != null &&
      level.index > Ladder.timedTask.index &&
      !allowed.contains(segment.axiomId);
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
      AnytimePeriod.week => day.addDays(-((day.weekday - weekStart) % 7)),
      AnytimePeriod.month => CivilDate(day.year, day.month, 1),
    };
    var logged = 0.0, anyDone = false;
    for (final e in events.forRef(ItemRef.item(item.id))) {
      if (e.mizanDay.compareTo(from) < 0 || e.mizanDay.compareTo(day) > 0) {
        continue;
      }
      if (e.kind == EventKind.done) anyDone = true;
      if (e.kind == EventKind.done ||
          e.kind == EventKind.amountAdded ||
          e.kind == EventKind.partial) {
        logged += e.amount ?? (e.kind == EventKind.done ? 1 : 0);
      }
    }
    final target = item.target;
    return TodayEntry(
      ref: ItemRef.item(item.id),
      occurrenceKey: key,
      logged: logged,
      target: target,
      // R50: a task is done by a `done` today.
      done: target != null && item.kind != ItemKind.task
          ? logged >= target
          : anyDone,
    );
  }

  final cards = <NowCard>[];
  final intake = <TodayEntry>[], habits = <TodayEntry>[];

  for (final p in PrayerId.values) {
    final w = pd.window(p, travelling: travelling);
    final ref = ItemRef.prayer(p);
    if (!w.contains(now) ||
        coverageForPrayer(p, day, periods, clock) == Coverage.hidden ||
        events
            .forRef(ref)
            .any((e) => e.mizanDay == day && _prayed.contains(e.kind))) {
      continue;
    }
    cards.add(
      NowCard(
        level: Ladder.prayer,
        ref: ref,
        occurrenceKey: occurrenceKey(ref, day, 0),
        start: w.start,
        deadline: w.end,
        isJumuah: p == PrayerId.dhuhr && pd.isFriday && !settings.jumuahAsDhuhr,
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
    travelling: travelling,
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
      ?freshStartCard(day, clock: clock, events: events, habitIds: habitIds),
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

  final brk = axiomDay.breakAt(now);
  final axiomId = segment?.axiomId ?? brk?.axiomId;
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
