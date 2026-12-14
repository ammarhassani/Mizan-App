import '../core/civil_date.dart';
import '../model/anchor.dart';
import '../model/item.dart';
import '../model/repeat.dart';
import '../model/timing.dart';

/// Scholar-reviewed content: a misspelt key must fail, not vanish (R89).
Map _strict(Object? j, Set<String> keys) {
  final m = j as Map;
  final extra = m.keys.where((k) => k != 'x-review' && !keys.contains(k));
  if (extra.isNotEmpty) throw FormatException('Unknown keys $extra', m);
  return m;
}

Map<String, String> _title(Object? j) => Map<String, String>.from(j as Map);

List<double> _nums(Object? j) => [
  for (final n in (j as List? ?? const [])) (n as num).toDouble(),
];

Set<String> _tags(Object? j) => {...(j as List? ?? const []).cast<String>()};

List<Timing>? _timings(Object? j) => j == null
    ? null
    : [for (final t in j as List) Timing.fromJson((t as Map).cast())];

List<Map> _entries(Map<String, Object?> file) =>
    (_strict(file, const {'presets'})['presets'] as List).cast<Map>();

final class IntakePreset {
  final String id;
  final Map<String, String> title;
  final AmountType amountType;
  final String? unit;
  final double? target;
  final List<double> quickAdds;
  final bool critical;
  final AnytimePeriod? period;
  final List<Timing>? timings;
  final Set<String> tags;
  const IntakePreset({
    required this.id,
    required this.title,
    required this.amountType,
    this.unit,
    this.target,
    this.quickAdds = const [],
    this.critical = false,
    this.period,
    this.timings,
    this.tags = const {},
  });

  static IntakePreset fromJson(Map j) {
    _strict(j, const {
      'id',
      'title',
      'amountType',
      'unit',
      'target',
      'quickAdds',
      'critical',
      'period',
      'timings',
      'tags',
    });
    return IntakePreset(
      id: j['id'] as String,
      title: _title(j['title']),
      amountType: AmountType.values.byName(j['amountType'] as String),
      unit: j['unit'] as String?,
      target: (j['target'] as num?)?.toDouble(),
      quickAdds: _nums(j['quickAdds']),
      critical: j['critical'] as bool? ?? false,
      period: j['period'] == null
          ? null
          : AnytimePeriod.values.byName(j['period'] as String),
      timings: _timings(j['timings']),
      tags: _tags(j['tags']),
    );
  }
}

/// [floors] are the path's. On a frequency path a floor is the count in the
/// habit's repeat (R9): the `TimesPer` count, the number of weekdays, or the
/// number of Hijri days. [repeat] holds the first floor, and a step-up to
/// floor n sets that count to n: `fast_mon_thu` [Mon] → [Mon, Thu]; the
/// White Days [13] → [13, 14] → [13, 14, 15]; `TimesPer` n a week (walking
/// and bedtime 3 → 5 → 7, so the top floor reaches the every-night rung;
/// gym 1 → 2 → 4, so the top floor reaches 15 a month).
/// The item's day amount is [target] (default the first floor) with
/// [quickAdds] (default the floors), logged as [amountType]: `tick` for a
/// yes/no habit (a fast, a session, a visit), else `measure`; [timings]
/// override [suggestedAnchor]; [repeat] defaults to daily. A worship preset
/// without [pathId] carries its own [references].
final class HabitPreset {
  final String id;
  final Map<String, String> title;
  final HabitClass habitClass;
  final String unit;
  final List<double> floors;
  final AmountType amountType;
  final AnchorRef? suggestedAnchor;
  final String? pathId;
  final Set<String> tags;
  final List<Timing>? timings;
  final RepeatRule? repeat;
  final double? target;
  final List<double>? quickAdds;
  final List<String> references;
  const HabitPreset({
    required this.id,
    required this.title,
    required this.habitClass,
    required this.unit,
    required this.floors,
    this.amountType = AmountType.measure,
    this.suggestedAnchor,
    this.pathId,
    this.tags = const {},
    this.timings,
    this.repeat,
    this.target,
    this.quickAdds,
    this.references = const [],
  });

  bool get isWorship =>
      habitClass == HabitClass.worshipVoluntary ||
      tags.any(const {kTagPrayer, kTagFast, kTagQuran}.contains);

  static HabitPreset fromJson(Map j) {
    _strict(j, const {
      'id',
      'title',
      'habitClass',
      'unit',
      'floors',
      'amountType',
      'suggestedAnchor',
      'pathId',
      'tags',
      'timings',
      'repeat',
      'target',
      'quickAdds',
      'references',
    });
    return HabitPreset(
      id: j['id'] as String,
      title: _title(j['title']),
      habitClass: HabitClass.values.byName(j['habitClass'] as String),
      unit: j['unit'] as String,
      floors: _nums(j['floors']),
      amountType: j['amountType'] == null
          ? AmountType.measure
          : AmountType.values.byName(j['amountType'] as String),
      suggestedAnchor: j['suggestedAnchor'] == null
          ? null
          : AnchorRef.fromJson((j['suggestedAnchor'] as Map).cast()),
      pathId: j['pathId'] as String?,
      tags: _tags(j['tags']),
      timings: _timings(j['timings']),
      repeat: j['repeat'] == null
          ? null
          : RepeatRule.fromJson((j['repeat'] as Map).cast()),
      target: (j['target'] as num?)?.toDouble(),
      quickAdds: j['quickAdds'] == null ? null : _nums(j['quickAdds']),
      references: [...(j['references'] as List? ?? const []).cast<String>()],
    );
  }
}

final class TaskPreset {
  final String id;
  final Map<String, String> title;
  final bool timed;
  final Duration? duration, reminderLead;
  const TaskPreset({
    required this.id,
    required this.title,
    this.timed = false,
    this.duration,
    this.reminderLead,
  });

  static TaskPreset fromJson(Map j) {
    _strict(j, const {
      'id',
      'title',
      'timed',
      'durationMinutes',
      'reminderLeadMinutes',
    });
    Duration? mins(String k) =>
        j[k] == null ? null : Duration(minutes: j[k] as int);
    return TaskPreset(
      id: j['id'] as String,
      title: _title(j['title']),
      timed: j['timed'] as bool? ?? false,
      duration: mins('durationMinutes'),
      reminderLead: mins('reminderLeadMinutes'),
    );
  }
}

/// Starter items a user can add in one tap.
final class PresetPack {
  final List<IntakePreset> intake;
  final List<HabitPreset> habits;
  final List<TaskPreset> tasks;
  const PresetPack({
    this.intake = const [],
    this.habits = const [],
    this.tasks = const [],
  });

  /// Each argument is one file: `{"presets": [...]}`.
  static PresetPack fromJson(
    Map<String, Object?> intake,
    Map<String, Object?> habits,
    Map<String, Object?> tasks,
  ) => PresetPack(
    intake: [for (final j in _entries(intake)) IntakePreset.fromJson(j)],
    habits: [for (final j in _entries(habits)) HabitPreset.fromJson(j)],
    tasks: [for (final j in _entries(tasks)) TaskPreset.fromJson(j)],
  );

  List<(String, Map<String, String>)> get _all => [
    for (final p in intake) (p.id, p.title),
    for (final p in habits) (p.id, p.title),
    for (final p in tasks) (p.id, p.title),
  ];

  /// One message per broken rule; empty means valid.
  List<String> validate() {
    final errors = <String>[];
    final seen = <String>{};
    for (final (id, title) in _all) {
      if (!seen.add(id)) errors.add('duplicate id $id');
      if ((title['en'] ?? '').isEmpty || (title['ar'] ?? '').isEmpty) {
        errors.add('$id: needs en and ar titles');
      }
      for (final e in toItem(
        id,
        id: id,
        startDate: CivilDate(2000, 1, 1),
      ).validate()) {
        errors.add('$id: $e');
      }
    }
    for (final p in habits) {
      if (p.isWorship && p.pathId == null && p.references.isEmpty) {
        errors.add('${p.id}: worship presets need a pathId or references');
      }
    }
    return errors;
  }

  Item toItem(
    String presetId, {
    required String id,
    required CivilDate startDate,
  }) {
    for (final p in intake) {
      if (p.id != presetId) continue;
      return Item(
        id: id,
        kind: ItemKind.intake,
        name: p.title['en']!,
        timings: p.timings ?? [AnytimeTiming(p.period ?? AnytimePeriod.day)],
        repeat: const DailyRepeat(),
        startDate: startDate,
        amountType: p.amountType,
        unit: p.unit,
        target: p.target,
        quickAdds: p.quickAdds,
        critical: p.critical,
        tags: p.tags,
      );
    }
    for (final p in habits) {
      if (p.id != presetId) continue;
      final a = p.suggestedAnchor;
      return Item(
        id: id,
        kind: ItemKind.habit,
        name: p.title['en']!,
        timings:
            p.timings ??
            [
              a == null
                  ? const AnytimeTiming(AnytimePeriod.day)
                  : AfterEventTiming(a),
            ],
        repeat: p.repeat ?? const DailyRepeat(),
        startDate: startDate,
        amountType: p.amountType,
        unit: p.unit,
        target: p.target ?? (p.floors.isEmpty ? null : p.floors.first),
        quickAdds: p.quickAdds ?? p.floors,
        habitClass: p.habitClass,
        tags: p.tags,
        details: {'pathId': ?p.pathId},
      );
    }
    for (final p in tasks) {
      if (p.id != presetId) continue;
      return Item(
        id: id,
        kind: ItemKind.task,
        name: p.title['en']!,
        // ponytail: timed tasks default to 09:00; the user edits it.
        timings: [
          p.timed
              ? FixedTiming(const ClockRef(9, 0), duration: p.duration)
              : const AnytimeTiming(AnytimePeriod.day),
        ],
        repeat: OnceRepeat(startDate),
        startDate: startDate,
        reminderLead: p.reminderLead,
      );
    }
    throw ArgumentError.value(presetId, 'presetId', 'unknown preset');
  }
}
