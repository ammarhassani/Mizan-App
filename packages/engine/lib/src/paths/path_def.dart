import '../grace/consistency.dart';
import '../model/item.dart';

enum RungMeasure { frequency, cumulative }

T _enum<T extends Enum>(List<T> values, Object? name) =>
    values.asNameMap()[name] ?? (throw FormatException('Unknown $T', name));

Map<String, String> _title(Object? j) => Map<String, String>.from(j as Map);

/// Scholar-reviewed content: a misspelt key must fail, not vanish (R89).
Map _strict(Object? j, Set<String> keys) {
  final m = j as Map;
  final extra = m.keys.where((k) => k != 'x-review' && !keys.contains(k));
  if (extra.isNotEmpty) throw FormatException('Unknown keys $extra', m);
  return m;
}

/// A sub-milestone; [title] keys `en`, `ar`.
final class StepDef {
  final double target;
  final Map<String, String> title;
  const StepDef({required this.target, this.title = const {}});
}

/// A milestone. [RungMeasure.frequency] counts credited days inside one
/// calendar [period] (week, Gregorian month or Hijri month);
/// [RungMeasure.cumulative] sums amounts since the rung started.
final class RungDef {
  final String id;
  final RungMeasure measure;
  final double target;
  final NaturalUnit? period;
  final List<StepDef> steps;
  final Map<String, String> title;
  const RungDef({
    required this.id,
    required this.measure,
    required this.target,
    this.period,
    required this.steps,
    this.title = const {},
  });
}

/// Sunnah ceilings for worship paths (spec §6.8).
final class PathCeilings {
  final double? maxDailyAmount;
  final int? maxUnitsPer, perDays;
  const PathCeilings({this.maxDailyAmount, this.maxUnitsPer, this.perDays});

  /// Whether a [floor] (a daily amount, or units per week under
  /// [maxUnitsPer] per [perDays]) stays within every ceiling.
  bool allows(double floor) =>
      (maxDailyAmount == null || floor <= maxDailyAmount!) &&
      (maxUnitsPer == null ||
          perDays == null ||
          floor <= 7 * maxUnitsPer! / perDays!);
}

final class PathDef {
  final String id;
  final int version;
  final HabitClass habitClass;
  final String unit;
  final List<double> floors;
  final List<RungDef> rungs;
  final PathCeilings ceilings;
  final Map<String, String> title;
  final List<String> references;
  final Set<String> tags;

  const PathDef({
    required this.id,
    required this.version,
    required this.habitClass,
    required this.unit,
    required this.floors,
    required this.rungs,
    this.ceilings = const PathCeilings(),
    this.title = const {},
    this.references = const [],
    this.tags = const {},
  });

  /// Throws [FormatException] on an unknown key (`x-review` aside).
  static PathDef fromJson(Map<String, Object?> j) {
    _strict(j, const {
      'id',
      'version',
      'habitClass',
      'unit',
      'floors',
      'ceilings',
      'title',
      'references',
      'tags',
      'rungs',
    });
    final c = _strict(j['ceilings'] ?? const {}, const {
      'maxDailyAmount',
      'maxUnitsPer',
      'perDays',
    });
    return PathDef(
      id: j['id'] as String,
      version: j['version'] as int,
      habitClass: _enum(HabitClass.values, j['habitClass']),
      unit: j['unit'] as String,
      floors: [for (final f in j['floors'] as List) (f as num).toDouble()],
      rungs: [
        for (final r in (j['rungs'] as List).map(
          (r) => _strict(r, const {
            'id',
            'measure',
            'target',
            'period',
            'steps',
            'title',
          }),
        ))
          RungDef(
            id: r['id'] as String,
            measure: _enum(RungMeasure.values, r['measure']),
            target: (r['target'] as num).toDouble(),
            period: r['period'] == null
                ? null
                : _enum(NaturalUnit.values, r['period']),
            steps: [
              for (final s in (r['steps'] as List).map(
                (s) => _strict(s, const {'target', 'title'}),
              ))
                StepDef(
                  target: (s['target'] as num).toDouble(),
                  title: _title(s['title']),
                ),
            ],
            title: _title(r['title']),
          ),
      ],
      ceilings: PathCeilings(
        maxDailyAmount: (c['maxDailyAmount'] as num?)?.toDouble(),
        maxUnitsPer: c['maxUnitsPer'] as int?,
        perDays: c['perDays'] as int?,
      ),
      title: _title(j['title']),
      references: (j['references'] as List).cast<String>().toList(),
      tags: (j['tags'] as List).cast<String>().toSet(),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'version': version,
    'habitClass': habitClass.name,
    'unit': unit,
    'floors': floors,
    'ceilings': {
      'maxDailyAmount': ?ceilings.maxDailyAmount,
      'maxUnitsPer': ?ceilings.maxUnitsPer,
      'perDays': ?ceilings.perDays,
    },
    'title': title,
    'references': references,
    'tags': tags.toList()..sort(),
    'rungs': [
      for (final r in rungs)
        {
          'id': r.id,
          'measure': r.measure.name,
          'target': r.target,
          'period': r.period?.name,
          'title': r.title,
          'steps': [
            for (final s in r.steps) {'target': s.target, 'title': s.title},
          ],
        },
    ],
  };

  /// One message per broken rule; empty means valid.
  List<String> validate() {
    final errors = <String>[];
    bool ascending(List<double> xs) {
      if (xs.isEmpty || xs.first <= 0) return false;
      for (var i = 1; i < xs.length; i++) {
        if (xs[i] <= xs[i - 1]) return false;
      }
      return true;
    }

    final PathCeilings(:maxUnitsPer, :perDays) = ceilings;

    if (floors.length < 2 || floors.length > 3 || !ascending(floors)) {
      errors.add('floors must be 2–3 positive ascending sizes');
    }
    if ((maxUnitsPer == null) != (perDays == null)) {
      errors.add('maxUnitsPer and perDays go together');
    }
    for (final f in floors) {
      if (!ceilings.allows(f)) errors.add('floor $f exceeds a Sunnah ceiling');
    }
    if (rungs.isEmpty) errors.add('rungs must not be empty');
    for (final r in rungs) {
      final steps = [for (final s in r.steps) s.target];
      if (!ascending(steps) || steps.last != r.target) {
        errors.add('rung ${r.id}: steps must ascend to the rung target');
      }
      if (r.measure != RungMeasure.frequency) continue;
      // ponytail: a month (either calendar) is 30 days here, so Dawud's fast
      // caps at 15.
      final days = switch (r.period) {
        NaturalUnit.week => 7,
        NaturalUnit.month || NaturalUnit.hijriMonth => 30,
        _ => null,
      };
      if (days == null) {
        errors.add(
          'rung ${r.id}: frequency needs a week, month or hijriMonth period',
        );
      } else if (maxUnitsPer != null &&
          perDays != null &&
          r.target > days * maxUnitsPer / perDays) {
        errors.add('rung ${r.id} exceeds a Sunnah ceiling');
      }
    }
    if (habitClass == HabitClass.worshipVoluntary) {
      if (references.isEmpty) errors.add('worship paths need references');
      if ((tags.contains(kTagQuran) || tags.contains(kTagFast)) &&
          ceilings.maxDailyAmount == null &&
          maxUnitsPer == null) {
        errors.add('quran and fast worship paths need a Sunnah ceiling');
      }
      if ((title['en'] ?? '').isEmpty || (title['ar'] ?? '').isEmpty) {
        errors.add('worship paths need en and ar titles');
      }
    }
    return errors;
  }
}

/// Steps at the quarters of [target], rounded up, unique; the last is
/// [target].
List<StepDef> _quarterSteps(int target) => [
  for (final t in {for (var k = 1; k <= 4; k++) (target * k / 4).ceil()})
    StepDef(target: t.toDouble()),
];

/// A life path for a custom habit: monthly frequency ladders (spec §6.8).
/// Titles are empty; the app supplies copy.
PathDef generateCustomPath({
  required String id,
  required String unit,
  required double floor,
  required NaturalUnit cadence,
}) => PathDef(
  id: id,
  version: 1,
  habitClass: HabitClass.life,
  unit: unit,
  floors: [floor, 2 * floor],
  rungs: [
    for (final (i, t)
        in (cadence == NaturalUnit.day
                ? const [8, 12, 16, 20, 24, 28]
                : const [4, 8, 12, 15])
            .indexed)
      RungDef(
        id: 'r$i',
        measure: RungMeasure.frequency,
        target: t.toDouble(),
        period: NaturalUnit.month,
        steps: _quarterSteps(t),
      ),
  ],
);
