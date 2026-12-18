import 'package:collection/collection.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/civil_date.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/timing.dart';
import '../schedule/occurrences.dart';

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

  /// Dhuhr, Asr or Isha while travelling: prayed as 2 rak'ahs (D3).
  final bool shortened;

  /// A prayer card when prayers are anchors only (no logging).
  final bool acknowledgeOnly;

  /// The occurrence's timing index (0 for prayers and season cards).
  final int index;

  /// A fixed occurrence's own time ([start] plus the reminder lead); null
  /// for any other timing. A missed dose is judged from it.
  final tz.TZDateTime? dueAt;

  const NowCard({
    required this.level,
    required this.ref,
    required this.occurrenceKey,
    this.start,
    this.deadline,
    this.optional = false,
    this.isJumuah = false,
    this.shortened = false,
    this.acknowledgeOnly = false,
    this.index = 0,
    this.dueAt,
  });

  /// The card for occurrence [o] of [item], at its level on the ladder.
  factory NowCard.of(Occurrence o, Item item, {bool optional = false}) =>
      NowCard(
        level: item.critical
            ? Ladder.criticalIntake
            : switch (item.kind) {
                ItemKind.task => Ladder.timedTask,
                ItemKind.habit => Ladder.timedHabit,
                _ => Ladder.timedIntake,
              },
        ref: o.ref,
        occurrenceKey: o.key,
        start: o.start,
        deadline: o.end,
        optional: optional,
        index: o.index,
        dueAt: o.timing is FixedTiming
            ? o.start?.add(item.reminderLead ?? Duration.zero)
            : null,
      );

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
      other.shortened == shortened &&
      other.acknowledgeOnly == acknowledgeOnly &&
      other.index == index &&
      other.dueAt == dueAt;
  @override
  int get hashCode => Object.hash(
    level,
    ref,
    occurrenceKey,
    start,
    deadline,
    optional,
    isJumuah,
    shortened,
    acknowledgeOnly,
    index,
    dueAt,
  );
  @override
  String toString() =>
      'NowCard(${level.name} $occurrenceKey $start..$deadline'
      '${dueAt == null ? '' : ', due $dueAt'}'
      '${optional ? ', optional' : ''}${isJumuah ? ', jumuah' : ''}'
      '${shortened ? ', shortened' : ''}'
      '${acknowledgeOnly ? ', acknowledgeOnly' : ''})';
}

final class TodayEntry {
  final ItemRef ref;
  final String occurrenceKey;
  final double logged;
  final double? target;
  final bool done;

  /// A critical dose's answer today when it was not taken: `doseSkipped`
  /// or `notSure`. Settled, not done: it is no longer open (R12).
  final EventKind? answer;

  const TodayEntry({
    required this.ref,
    required this.occurrenceKey,
    required this.logged,
    this.target,
    required this.done,
    this.answer,
  });

  @override
  bool operator ==(Object other) =>
      other is TodayEntry &&
      other.ref == ref &&
      other.occurrenceKey == occurrenceKey &&
      other.logged == logged &&
      other.target == target &&
      other.done == done &&
      other.answer == answer;
  @override
  int get hashCode =>
      Object.hash(ref, occurrenceKey, logged, target, done, answer);
  @override
  String toString() =>
      'TodayEntry($occurrenceKey $logged/${target ?? '-'}'
      '${done ? ', done' : ''}${answer == null ? '' : ', ${answer!.name}'})';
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

  /// Neither done nor a settled dose answer (R12).
  int get openCount => [
    ...intake,
    ...habits,
    ...tasks,
  ].where((e) => !e.done && e.answer == null).length;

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

  /// The prayer break's own end, while [pausedFor] is set.
  final tz.TZDateTime? breakUntil;
  const AxiomBanner(
    this.axiomId, {
    required this.until,
    this.pausedFor,
    this.breakUntil,
  });

  @override
  bool operator ==(Object other) =>
      other is AxiomBanner &&
      other.axiomId == axiomId &&
      other.until == until &&
      other.pausedFor == pausedFor &&
      other.breakUntil == breakUntil;
  @override
  int get hashCode => Object.hash(axiomId, until, pausedFor, breakUntil);
  @override
  String toString() =>
      'AxiomBanner($axiomId until $until'
      '${pausedFor == null ? '' : ', paused for ${pausedFor!.name}'}'
      '${breakUntil == null ? '' : ', break until $breakUntil'})';
}

/// Last night's night wird, still open to make up this morning (Muslim 747).
final class MakeUp {
  final ItemRef ref;
  final CivilDate missedDay;
  const MakeUp(this.ref, this.missedDay);

  @override
  bool operator ==(Object other) =>
      other is MakeUp && other.ref == ref && other.missedDay == missedDay;
  @override
  int get hashCode => Object.hash(ref, missedDay);
  @override
  String toString() => 'MakeUp($ref ${missedDay.toIso()})';
}

final class NowQueue {
  final List<NowCard> cards;
  final TodaysList todaysList;
  final AxiomBanner? banner;

  /// Null while a state hides prayers (Excused): [nextPrayerAt] is then a
  /// time alone, never a prayer's name (red line 10).
  final PrayerId? nextPrayer;
  final tz.TZDateTime nextPrayerAt;
  final bool welcomeBack;
  final List<MakeUp> makeUps;

  const NowQueue({
    required this.cards,
    required this.todaysList,
    this.banner,
    required this.nextPrayer,
    required this.nextPrayerAt,
    this.welcomeBack = false,
    this.makeUps = const [],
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
      other.welcomeBack == welcomeBack &&
      const ListEquality<MakeUp>().equals(other.makeUps, makeUps);
  @override
  int get hashCode => Object.hash(
    const ListEquality<NowCard>().hash(cards),
    todaysList,
    banner,
    nextPrayer,
    nextPrayerAt,
    welcomeBack,
    const ListEquality<MakeUp>().hash(makeUps),
  );
  @override
  String toString() =>
      'NowQueue($cards, $todaysList, banner: $banner, '
      'next: ${nextPrayer?.name ?? 'unnamed'} $nextPrayerAt'
      '${welcomeBack ? ', welcomeBack' : ''}'
      '${makeUps.isEmpty ? '' : ', makeUps: $makeUps'})';
}
