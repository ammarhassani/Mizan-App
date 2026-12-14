import 'package:collection/collection.dart';
import 'package:timezone/timezone.dart' as tz;

import '../config.dart';
import '../core/civil_date.dart';
import '../grace/state_periods.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../now/day_context.dart';
import '../now/now_queue.dart';
import '../schedule/axioms.dart';
import '../schedule/occurrences.dart';

/// Channels in priority order: earlier channels survive the budget first.
enum NotificationChannel { critical, task, adhan, digest, axiom }

enum InterruptionLevel { passive, active, timeSensitive }

final class PlannedNotification {
  final String id;
  final NotificationChannel channel;
  final tz.TZDateTime at;
  final String templateId;
  final Map<String, String> args;
  final ItemRef? ref;
  final String? occurrenceKey;
  final InterruptionLevel level;
  final bool exact;

  const PlannedNotification({
    required this.id,
    required this.channel,
    required this.at,
    required this.templateId,
    this.args = const {},
    this.ref,
    this.occurrenceKey,
    required this.level,
    this.exact = false,
  });

  @override
  bool operator ==(Object other) =>
      other is PlannedNotification &&
      other.id == id &&
      other.channel == channel &&
      other.at == at &&
      other.templateId == templateId &&
      const MapEquality<String, String>().equals(other.args, args) &&
      other.ref == ref &&
      other.occurrenceKey == occurrenceKey &&
      other.level == level &&
      other.exact == exact;
  @override
  int get hashCode => Object.hash(
    id,
    channel,
    at,
    templateId,
    const MapEquality<String, String>().hash(args),
    ref,
    occurrenceKey,
    level,
    exact,
  );
  @override
  String toString() =>
      'PlannedNotification($id $at $templateId $args ${level.name}'
      '${exact ? ' exact' : ''})';
}

final class NotificationPrefs {
  final Map<PrayerId, bool> adhan;

  /// Unique, in the order given (R90).
  final List<PrayerId> digestAfter;
  final bool axiomStartReminder, calmMode;

  NotificationPrefs({
    Map<PrayerId, bool> adhan = const {},
    List<PrayerId>? digestAfter,
    this.axiomStartReminder = false,
    this.calmMode = false,
  }) : adhan = {for (final p in PrayerId.values) p: adhan[p] ?? false},
       digestAfter = List.unmodifiable({
         ...digestAfter ??
             const [PrayerId.fajr, PrayerId.dhuhr, PrayerId.maghrib],
       });

  factory NotificationPrefs.defaults() => NotificationPrefs();

  NotificationPrefs copyWith({
    Map<PrayerId, bool>? adhan,
    List<PrayerId>? digestAfter,
    bool? axiomStartReminder,
    bool? calmMode,
  }) => NotificationPrefs(
    adhan: adhan ?? this.adhan,
    digestAfter: digestAfter ?? this.digestAfter,
    axiomStartReminder: axiomStartReminder ?? this.axiomStartReminder,
    calmMode: calmMode ?? this.calmMode,
  );

  Map<String, Object?> toJson() => {
    'adhan': {for (final e in adhan.entries) e.key.name: e.value},
    'digestAfter': [for (final p in digestAfter) p.name],
    'axiomStartReminder': axiomStartReminder,
    'calmMode': calmMode,
  };

  static NotificationPrefs fromJson(Map<String, Object?> j) {
    final a = (j['adhan'] as Map?) ?? const {};
    final digests = j['digestAfter'] as List?;
    return NotificationPrefs(
      adhan: {
        for (final p in PrayerId.values) p: (a[p.name] as bool?) ?? false,
      },
      digestAfter: digests == null
          ? null
          : [for (final n in digests) PrayerId.values.byName(n as String)],
      axiomStartReminder: j['axiomStartReminder'] as bool? ?? false,
      calmMode: j['calmMode'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs &&
      const MapEquality<PrayerId, bool>().equals(other.adhan, adhan) &&
      const ListEquality<PrayerId>().equals(other.digestAfter, digestAfter) &&
      other.axiomStartReminder == axiomStartReminder &&
      other.calmMode == calmMode;
  @override
  int get hashCode => Object.hash(
    const MapEquality<PrayerId, bool>().hash(adhan),
    const ListEquality<PrayerId>().hash(digestAfter),
    axiomStartReminder,
    calmMode,
  );
  @override
  String toString() =>
      'NotificationPrefs(adhan: $adhan, digestAfter: $digestAfter, '
      'axiomStartReminder: $axiomStartReminder, calmMode: $calmMode)';
}

const _answered = {
  EventKind.done,
  EventKind.skipped,
  EventKind.taken,
  EventKind.doseSkipped,
  EventKind.notSure,
};

/// The notifications to schedule in `[from, from + horizon)`, at most
/// [budget], filled by channel priority (spec §6.14).
List<PlannedNotification> planNotifications({
  required tz.TZDateTime from,
  required DayContext Function(CivilDate mizanDay) contextFor,
  required NotificationPrefs prefs,
  Duration horizon = kNotificationHorizon,
  int budget = kNotificationBudget,
}) {
  final contexts = <CivilDate, DayContext>{};
  DayContext ctxOf(CivilDate d) => contexts.putIfAbsent(d, () => contextFor(d));
  // Days are named in the clock's zone, whatever zone [from] carries (R79).
  from = tz.TZDateTime.from(
    from,
    ctxOf(CivilDate(from.year, from.month, from.day)).clock.loc.zone,
  );
  final to = from.add(horizon);
  bool inRange(tz.TZDateTime t) => !t.isBefore(from) && t.isBefore(to);
  final all = <PlannedNotification>[];
  void add(PlannedNotification n) {
    if (inRange(n.at) &&
        (!prefs.calmMode ||
            n.channel.index <= NotificationChannel.adhan.index)) {
      all.add(n);
    }
  }

  final first = CivilDate(from.year, from.month, from.day).addDays(-1);
  final last = CivilDate(to.year, to.month, to.day);
  for (var day = first; day.compareTo(last) <= 0; day = day.addDays(1)) {
    final ctx = ctxOf(day);
    final clock = ctx.clock;
    final periods = statePeriodsFrom(ctx.events);
    final pd = clock.prayerDay(day);
    final histories = ctx.items.values;
    final sick = sickAxiomIds(day, histories, periods, clock);
    final travelling = isTravelling(clock.mizanDayWindow(day).start, periods);
    final occs = expandOccurrences(
      day,
      items: histories,
      clock: clock,
      events: ctx.events,
      weekStart: clock.settings.weekStart,
      travelling: travelling,
      coveredBySick: sick,
    );
    bool answered(String key) =>
        ctx.events.forOccurrence(key).any((e) => _answered.contains(e.kind));
    bool hidden(Item item) =>
        coverageForItem(
          item,
          day,
          periods,
          clock,
          quranInExcused: clock.settings.quranInExcused,
        ) ==
        Coverage.hidden;
    final timed = [
      for (final o in occs)
        if (o.start != null) (o, ctx.items[o.ref.id]!.at(day)!),
    ];

    for (final (o, item) in timed) {
      if (answered(o.key) || hidden(item)) continue;
      final start = o.start!;
      if (item.kind == ItemKind.intake && item.critical) {
        final named = item.showNameOnLockScreen;
        for (final (suffix, at) in [
          ('', start),
          (':followup', start.add(kCriticalFollowUp)),
        ]) {
          add(
            PlannedNotification(
              id: 'critical|${o.key}$suffix',
              channel: NotificationChannel.critical,
              at: at,
              templateId: named ? 'reminder.named' : 'reminder.generic',
              args: named ? {'name': item.name} : const {},
              ref: o.ref,
              occurrenceKey: o.key,
              level: InterruptionLevel.timeSensitive,
              exact: true,
            ),
          );
        }
      } else if (item.kind == ItemKind.task) {
        add(
          PlannedNotification(
            id: 'task|${o.key}',
            channel: NotificationChannel.task,
            at: start,
            templateId: 'task.upcoming',
            args: {'name': item.name},
            ref: o.ref,
            occurrenceKey: o.key,
            level: InterruptionLevel.active,
          ),
        );
      }
    }

    for (final p in PrayerId.values) {
      if (prefs.adhan[p] != true ||
          coverageForPrayer(p, day, periods, clock) == Coverage.hidden) {
        continue;
      }
      final ref = ItemRef.prayer(p);
      final key = occurrenceKey(ref, day, 0);
      add(
        PlannedNotification(
          id: 'adhan|$key',
          channel: NotificationChannel.adhan,
          at: pd.start[p]!,
          templateId: 'adhan',
          args: {'prayer': p.name},
          ref: ref,
          occurrenceKey: key,
          level: InterruptionLevel.timeSensitive,
          exact: true,
        ),
      );
    }

    final digests = [
      for (final p in prefs.digestAfter) (p, pd.start[p]!.add(kDigestDelay)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    for (final (i, (p, t)) in digests.indexed) {
      if (!inRange(t) || prefs.calmMode) continue;
      final end = i + 1 < digests.length
          ? digests[i + 1].$2
          : clock.mizanDayWindow(day).end;
      final timedCount = timed.where((e) {
        final (o, item) = e;
        final s = o.start!;
        return !hidden(item) &&
            (item.kind == ItemKind.habit && item.mode != ItemMode.graduated ||
                item.kind == ItemKind.intake && !item.critical) &&
            !s.isBefore(t) &&
            s.isBefore(end) &&
            !answered(o.key);
      }).length;
      // Open Today's-list entries, minus graduated habits and hidden items.
      final list = buildNowQueue(t, ctx).todaysList;
      final listCount = [...list.intake, ...list.habits, ...list.tasks].where((
        e,
      ) {
        final item = ctx.items[e.ref.id]?.at(day);
        return !e.done &&
            item != null &&
            item.mode != ItemMode.graduated &&
            !hidden(item);
      }).length;
      final count = listCount + timedCount;
      if (count == 0) continue;
      add(
        PlannedNotification(
          id: 'digest|${day.toIso()}|${p.name}',
          channel: NotificationChannel.digest,
          at: t,
          templateId: 'digest',
          args: {'count': '$count'},
          level: InterruptionLevel.passive,
        ),
      );
    }

    if (prefs.axiomStartReminder && !prefs.calmMode) {
      final axioms = histories.where((h) => h.at(day)?.kind == ItemKind.axiom);
      final axiomDay = axiomDayFor(
        day,
        axioms: axioms,
        clock: clock,
        events: ctx.events,
        coveredBySick: sick,
        weekStart: clock.settings.weekStart,
        travelling: travelling,
      );
      for (final h in axioms) {
        final at = axiomDay.startOf(h.id);
        if (at == null) continue;
        add(
          PlannedNotification(
            id: 'axiom|${h.id}|${day.toIso()}',
            channel: NotificationChannel.axiom,
            at: at,
            templateId: 'axiom.start',
            args: {'name': h.at(day)!.name},
            ref: ItemRef.item(h.id),
            level: InterruptionLevel.passive,
          ),
        );
      }
    }
  }

  int byTime(PlannedNotification a, PlannedNotification b) {
    final c = a.at.compareTo(b.at);
    if (c != 0) return c;
    final k = a.channel.index - b.channel.index;
    return k != 0 ? k : a.id.compareTo(b.id);
  }

  final byPriority = all.sorted((a, b) {
    final k = a.channel.index - b.channel.index;
    return k != 0 ? k : byTime(a, b);
  });
  return byPriority.take(budget).toList()..sort(byTime);
}
