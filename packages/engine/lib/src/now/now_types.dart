import 'package:collection/collection.dart';
import 'package:timezone/timezone.dart' as tz;

import '../model/anchor.dart';
import '../model/event.dart';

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
      other.shortened == shortened &&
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
    shortened,
    acknowledgeOnly,
  );
  @override
  String toString() =>
      'NowCard(${level.name} $occurrenceKey $start..$deadline'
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
