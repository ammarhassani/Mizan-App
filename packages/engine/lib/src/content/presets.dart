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

/// The repeat and timings at one floor: either may be left as the preset's.
typedef FloorPlan = ({RepeatRule? repeat, List<int>? timings});

/// [floors] are the path's. A floor that changes the habit carries a
/// [FloorPlan] in [perFloor] (R5, R9): on a frequency path its repeat holds
/// that count (a `TimesPer` count, weekdays, Hijri days); on a path of
/// several anchors it picks the timings, by index. JSON: each `floors`
/// entry is a number or `{"floor", "repeat"?, "timings"?}`. Tasbih runs
/// Fajr; then Fajr, Maghrib and Isha (the evening prayers, most often at
/// home); then all five. The item's day amount is [target] (default the
/// floor) with [quickAdds] (default the floors), logged as [amountType]:
/// `tick` for a yes/no habit (a fast, a session, a visit), else `measure`;
/// [timings] override [suggestedAnchor]; [repeat] defaults to daily. A
/// worship preset without [pathId] carries its own [references].
final class HabitPreset {
  final String id;
  final Map<String, String> title;
  final HabitClass habitClass;
  final String unit;
  final List<double> floors;
  final Map<double, FloorPlan> perFloor;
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
    this.perFloor = const {},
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
    final floors = <double>[];
    final perFloor = <double, FloorPlan>{};
    for (final f in j['floors'] as List? ?? const []) {
      if (f is num) {
        floors.add(f.toDouble());
        continue;
      }
      final m = _strict(f, const {'floor', 'repeat', 'timings'});
      final n = (m['floor'] as num).toDouble();
      floors.add(n);
      perFloor[n] = (
        repeat: m['repeat'] == null
            ? null
            : RepeatRule.fromJson((m['repeat'] as Map).cast()),
        timings: m['timings'] == null
            ? null
            : [for (final i in m['timings'] as List) i as int],
      );
    }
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
      floors: floors,
      perFloor: perFloor,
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
    // A floor's timing indexes first: a bad one cannot build an item.
    final broken = <String>{};
    for (final p in habits) {
      final count = p.timings?.length ?? 1;
      for (final MapEntry(key: f, value: plan) in p.perFloor.entries) {
        final picked = plan.timings;
        if (picked != null &&
            (picked.isEmpty ||
                picked.toSet().length != picked.length ||
                picked.any((i) => i < 0 || i >= count))) {
          errors.add('${p.id}: floor $f has a bad timing index $picked');
          broken.add(p.id);
        }
      }
    }
    final seen = <String>{};
    for (final (id, title) in _all) {
      if (!seen.add(id)) errors.add('duplicate id $id');
      if ((title['en'] ?? '').isEmpty || (title['ar'] ?? '').isEmpty) {
        errors.add('$id: needs en and ar titles');
      }
      if (broken.contains(id)) continue;
      final floors = habits.where((p) => p.id == id).firstOrNull?.perFloor.keys;
      for (final f in <double?>[null, ...?floors]) {
        for (final e in toItem(
          id,
          id: id,
          startDate: CivilDate(2000, 1, 1),
          floor: f,
        ).validate()) {
          errors.add('$id${f == null ? '' : ' at floor $f'}: $e');
        }
      }
    }
    for (final p in habits) {
      if (p.isWorship && p.pathId == null && p.references.isEmpty) {
        errors.add('${p.id}: worship presets need a pathId or references');
      }
    }
    return errors;
  }

  /// The item for [presetId], at [floor] (a habit's; default its first).
  Item toItem(
    String presetId, {
    required String id,
    required CivilDate startDate,
    double? floor,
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
      final f = floor ?? p.floors.firstOrNull;
      if (floor != null && !p.floors.contains(floor)) {
        throw ArgumentError.value(floor, 'floor', 'not a floor of $presetId');
      }
      final plan = p.perFloor[f];
      final a = p.suggestedAnchor;
      final timings =
          p.timings ??
          [
            a == null
                ? const AnytimeTiming(AnytimePeriod.day)
                : AfterEventTiming(a),
          ];
      return Item(
        id: id,
        kind: ItemKind.habit,
        name: p.title['en']!,
        timings: [
          for (final i in plan?.timings ?? timings.indexed.map((x) => x.$1))
            timings[i],
        ],
        repeat: plan?.repeat ?? p.repeat ?? const DailyRepeat(),
        startDate: startDate,
        amountType: p.amountType,
        unit: p.unit,
        target: p.target ?? f,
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
