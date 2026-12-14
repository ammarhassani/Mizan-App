import 'package:collection/collection.dart';

import '../core/civil_date.dart';
import 'anchor.dart';
import 'repeat.dart';
import 'timing.dart';

const kTagPrayer = 'prayer';
const kTagFast = 'fast';
const kTagQuran = 'quran';
const kTagNight = 'night';

/// With [kTagFast]: due only for a Ramadan fast (suhoor, iftar), so it never
/// prompts a fast every day of the year.
const kTagRamadan = 'ramadan';

/// The two rak'ahs of Fajr: prayed after dawn, before the obligatory prayer
/// (Muslim 723), the one voluntary prayer allowed in [Fajr, sunrise) (R8).
const kTagFajrSunnah = 'fajr_sunnah';

enum ItemKind { axiom, intake, habit, task }

enum HabitClass { worshipVoluntary, life }

enum AmountType { tick, count, measure }

enum ItemMode { normal, noNumbers, paused, graduated }

const _deep = DeepCollectionEquality();

final class Item {
  final String id;
  final ItemKind kind;
  final String name;
  final String? icon;
  final List<Timing> timings;
  final RepeatRule repeat;
  final CivilDate startDate;
  final CivilDate? endDate;
  final AmountType amountType;
  final String? unit;
  final double? target;
  final List<double> quickAdds;
  final bool critical;
  final HabitClass? habitClass;
  final CivilDate? deadline;
  final Duration? reminderLead;
  final Set<String> allowedDuring;
  final Set<String> tags;
  final ItemMode mode;
  final bool archived;
  final bool showNameOnLockScreen;
  final Map<String, Object?> details;

  const Item({
    required this.id,
    required this.kind,
    required this.name,
    required this.timings,
    required this.repeat,
    required this.startDate,
    this.icon,
    this.endDate,
    this.amountType = AmountType.tick,
    this.unit,
    this.target,
    this.quickAdds = const [],
    this.critical = false,
    this.habitClass,
    this.deadline,
    this.reminderLead,
    this.allowedDuring = const {},
    this.tags = const {},
    this.mode = ItemMode.normal,
    this.archived = false,
    this.showNameOnLockScreen = false,
    this.details = const {},
  });

  // ponytail: nullable fields can't be reset to null via copyWith.
  Item copyWith({
    String? id,
    ItemKind? kind,
    String? name,
    String? icon,
    List<Timing>? timings,
    RepeatRule? repeat,
    CivilDate? startDate,
    CivilDate? endDate,
    AmountType? amountType,
    String? unit,
    double? target,
    List<double>? quickAdds,
    bool? critical,
    HabitClass? habitClass,
    CivilDate? deadline,
    Duration? reminderLead,
    Set<String>? allowedDuring,
    Set<String>? tags,
    ItemMode? mode,
    bool? archived,
    bool? showNameOnLockScreen,
    Map<String, Object?>? details,
  }) => Item(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    timings: timings ?? this.timings,
    repeat: repeat ?? this.repeat,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    amountType: amountType ?? this.amountType,
    unit: unit ?? this.unit,
    target: target ?? this.target,
    quickAdds: quickAdds ?? this.quickAdds,
    critical: critical ?? this.critical,
    habitClass: habitClass ?? this.habitClass,
    deadline: deadline ?? this.deadline,
    reminderLead: reminderLead ?? this.reminderLead,
    allowedDuring: allowedDuring ?? this.allowedDuring,
    tags: tags ?? this.tags,
    mode: mode ?? this.mode,
    archived: archived ?? this.archived,
    showNameOnLockScreen: showNameOnLockScreen ?? this.showNameOnLockScreen,
    details: details ?? this.details,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'name': name,
    'icon': icon,
    'timings': [for (final t in timings) t.toJson()],
    'repeat': repeat.toJson(),
    'startDate': startDate.toIso(),
    'endDate': endDate?.toIso(),
    'amountType': amountType.name,
    'unit': unit,
    'target': target,
    'quickAdds': quickAdds,
    'critical': critical,
    'habitClass': habitClass?.name,
    'deadline': deadline?.toIso(),
    'reminderLeadMinutes': reminderLead?.inMinutes,
    'allowedDuring': allowedDuring.toList()..sort(),
    'tags': tags.toList()..sort(),
    'mode': mode.name,
    'archived': archived,
    'showNameOnLockScreen': showNameOnLockScreen,
    'details': details,
  };

  static Item fromJson(Map<String, Object?> j) {
    CivilDate? date(String k) =>
        j[k] == null ? null : CivilDate.parse(j[k] as String);
    return Item(
      id: j['id'] as String,
      kind: ItemKind.values.byName(j['kind'] as String),
      name: j['name'] as String,
      icon: j['icon'] as String?,
      timings: [
        for (final t in j['timings'] as List)
          Timing.fromJson((t as Map).cast()),
      ],
      repeat: RepeatRule.fromJson((j['repeat'] as Map).cast()),
      startDate: CivilDate.parse(j['startDate'] as String),
      endDate: date('endDate'),
      amountType: AmountType.values.byName(j['amountType'] as String),
      unit: j['unit'] as String?,
      target: (j['target'] as num?)?.toDouble(),
      quickAdds: [
        for (final q in j['quickAdds'] as List) (q as num).toDouble(),
      ],
      critical: j['critical'] as bool,
      habitClass: j['habitClass'] == null
          ? null
          : HabitClass.values.byName(j['habitClass'] as String),
      deadline: date('deadline'),
      reminderLead: j['reminderLeadMinutes'] == null
          ? null
          : Duration(minutes: j['reminderLeadMinutes'] as int),
      allowedDuring: {...(j['allowedDuring'] as List).cast<String>()},
      tags: {...(j['tags'] as List).cast<String>()},
      mode: ItemMode.values.byName(j['mode'] as String),
      archived: j['archived'] as bool,
      showNameOnLockScreen: j['showNameOnLockScreen'] as bool,
      details: (j['details'] as Map).cast<String, Object?>(),
    );
  }

  /// One message per broken rule; empty means valid.
  List<String> validate() {
    final errors = <String>[];
    if (timings.isEmpty) {
      errors.add('timings must not be empty');
    } else if (timings.length > 1 && timings.any((t) => t is AnytimeTiming)) {
      errors.add('anytime timing must be the only timing');
    }
    if (critical && kind != ItemKind.intake) {
      errors.add('critical is only for intake');
    }
    if ((habitClass != null) != (kind == ItemKind.habit)) {
      errors.add('habitClass must be set iff kind is habit');
    }
    if (kind == ItemKind.axiom &&
        !timings.every(
          (t) => t is WindowTiming || (t is FixedTiming && t.duration != null),
        )) {
      errors.add('axiom timings must be windows or fixed with a duration');
    }
    if (_badItemDone()) {
      errors.add(
        'itemDone anchor only valid as another item\'s afterEvent anchor',
      );
    }
    if (amountType == AmountType.measure && unit == null) {
      errors.add('measure needs a unit');
    }
    if (target != null && target! <= 0) errors.add('target must be > 0');
    final r = repeat;
    final repeatError = switch (r) {
      OnceRepeat() when r.date.compareTo(startDate) < 0 =>
        'once date is before startDate',
      EveryNDaysRepeat() when r.n < 1 => 'everyNDays n must be >= 1',
      TimesPerRepeat() when r.count < 1 => 'timesPer count must be >= 1',
      WeekdaysRepeat() when r.weekdays.isEmpty => 'weekdays must not be empty',
      MonthlyGregorianRepeat() when r.day < 1 || r.day > 31 =>
        'gregorian day must be 1..31',
      MonthlyHijriRepeat() when r.days.isEmpty =>
        'hijri days must not be empty',
      MonthlyHijriRepeat() when r.days.any((d) => d < 1 || d > 30) =>
        'hijri day must be 1..30',
      _ => null,
    };
    if (repeatError != null) errors.add(repeatError);
    return errors;
  }

  bool _badItemDone() {
    bool inRef(TimeRef? t) =>
        t is AnchorOffsetRef && t.anchor is ItemDoneAnchor;
    for (final t in timings) {
      final bad = switch (t) {
        AnytimeTiming() => false,
        FixedTiming() => inRef(t.at),
        WindowTiming() => inRef(t.start) || inRef(t.end),
        AfterEventTiming() =>
          inRef(t.deadline) ||
              (t.anchor is ItemDoneAnchor &&
                  (t.anchor as ItemDoneAnchor).itemId == id),
      };
      if (bad) return true;
    }
    return false;
  }

  @override
  bool operator ==(Object other) =>
      other is Item && _deep.equals(toJson(), other.toJson());
  @override
  int get hashCode => _deep.hash(toJson());
}

final class ItemRevision {
  final CivilDate effectiveFrom;
  final Item item;
  const ItemRevision(this.effectiveFrom, this.item);
}

// Stable: same-day edits keep their given order, so the later one wins.
List<ItemRevision> _stableByDate(List<ItemRevision> r) {
  final l = r.toList();
  mergeSort(l, compare: (a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
  return l;
}

/// Every version of one item, so past days are judged by the rules of their day.
final class ItemHistory {
  final String id;
  final List<ItemRevision> revisions;

  ItemHistory(this.id, List<ItemRevision> revisions)
    : revisions = _stableByDate(revisions) {
    if (revisions.isEmpty) throw ArgumentError('revisions must not be empty');
  }

  Item get latest => revisions.last.item;

  Item? at(CivilDate day) {
    Item? found;
    for (final r in revisions) {
      if (r.effectiveFrom.compareTo(day) > 0) break;
      found = r.item;
    }
    return found;
  }
}
