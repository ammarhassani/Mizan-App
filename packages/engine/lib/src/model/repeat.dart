import 'package:collection/collection.dart';

import '../core/civil_date.dart';

enum RepeatPeriod { week, month }

/// Which days an item occurs on.
sealed class RepeatRule {
  const RepeatRule();

  Map<String, Object?> toJson();

  static RepeatRule fromJson(Map<String, Object?> j) => switch (j['type']) {
    'once' => OnceRepeat(CivilDate.parse(j['date'] as String)),
    'daily' => const DailyRepeat(),
    'weekdays' => WeekdaysRepeat({...(j['weekdays'] as List).cast<int>()}),
    'timesPer' => TimesPerRepeat(
      j['count'] as int,
      RepeatPeriod.values.byName(j['period'] as String),
    ),
    'everyNDays' => EveryNDaysRepeat(j['n'] as int),
    'monthlyGregorian' => MonthlyGregorianRepeat(j['day'] as int),
    // `day` is the single-day form written before `days` (R15).
    'monthlyHijri' => MonthlyHijriRepeat(
      j['days'] == null
          ? {j['day'] as int}
          : {...(j['days'] as List).cast<int>()},
    ),
    'linked' => LinkedRepeat(j['itemId'] as String),
    final t => throw FormatException('Unknown repeat type', t),
  };
}

final class OnceRepeat extends RepeatRule {
  final CivilDate date;
  const OnceRepeat(this.date);
  @override
  Map<String, Object?> toJson() => {'type': 'once', 'date': date.toIso()};
  @override
  bool operator ==(Object other) => other is OnceRepeat && other.date == date;
  @override
  int get hashCode => Object.hash('once', date);
}

final class DailyRepeat extends RepeatRule {
  const DailyRepeat();
  @override
  Map<String, Object?> toJson() => {'type': 'daily'};
  @override
  bool operator ==(Object other) => other is DailyRepeat;
  @override
  int get hashCode => 'daily'.hashCode;
}

/// Weekdays use `DateTime.monday`..`DateTime.sunday` (1..7).
final class WeekdaysRepeat extends RepeatRule {
  final Set<int> weekdays;
  const WeekdaysRepeat(this.weekdays);
  @override
  Map<String, Object?> toJson() => {
    'type': 'weekdays',
    'weekdays': weekdays.toList()..sort(),
  };
  @override
  bool operator ==(Object other) =>
      other is WeekdaysRepeat &&
      const SetEquality<int>().equals(other.weekdays, weekdays);
  @override
  int get hashCode =>
      Object.hash('weekdays', const SetEquality<int>().hash(weekdays));
}

final class TimesPerRepeat extends RepeatRule {
  final int count;
  final RepeatPeriod period;
  const TimesPerRepeat(this.count, this.period);
  @override
  Map<String, Object?> toJson() => {
    'type': 'timesPer',
    'count': count,
    'period': period.name,
  };
  @override
  bool operator ==(Object other) =>
      other is TimesPerRepeat && other.count == count && other.period == period;
  @override
  int get hashCode => Object.hash('timesPer', count, period);
}

final class EveryNDaysRepeat extends RepeatRule {
  final int n;
  const EveryNDaysRepeat(this.n);
  @override
  Map<String, Object?> toJson() => {'type': 'everyNDays', 'n': n};
  @override
  bool operator ==(Object other) => other is EveryNDaysRepeat && other.n == n;
  @override
  int get hashCode => Object.hash('everyNDays', n);
}

final class MonthlyGregorianRepeat extends RepeatRule {
  final int day;
  const MonthlyGregorianRepeat(this.day);
  @override
  Map<String, Object?> toJson() => {'type': 'monthlyGregorian', 'day': day};
  @override
  bool operator ==(Object other) =>
      other is MonthlyGregorianRepeat && other.day == day;
  @override
  int get hashCode => Object.hash('monthlyGregorian', day);
}

/// Hijri days of each month (1..30), e.g. the White Days {13, 14, 15}.
final class MonthlyHijriRepeat extends RepeatRule {
  final Set<int> days;
  const MonthlyHijriRepeat(this.days);
  @override
  Map<String, Object?> toJson() => {
    'type': 'monthlyHijri',
    'days': days.toList()..sort(),
  };
  @override
  bool operator ==(Object other) =>
      other is MonthlyHijriRepeat &&
      const SetEquality<int>().equals(other.days, days);
  @override
  int get hashCode =>
      Object.hash('monthlyHijri', const SetEquality<int>().hash(days));
}

/// Occurs whenever another item occurs.
final class LinkedRepeat extends RepeatRule {
  final String itemId;
  const LinkedRepeat(this.itemId);
  @override
  Map<String, Object?> toJson() => {'type': 'linked', 'itemId': itemId};
  @override
  bool operator ==(Object other) =>
      other is LinkedRepeat && other.itemId == itemId;
  @override
  int get hashCode => Object.hash('linked', itemId);
}
