enum SeasonLayer { weekly, monthly, annual }

sealed class SeasonTrigger {
  const SeasonTrigger();
}

/// [weekday] is `DateTime.monday`..`DateTime.sunday`.
final class WeekdayTrigger extends SeasonTrigger {
  final int weekday;
  const WeekdayTrigger(this.weekday);
}

/// [month] null means every Hijri month.
final class HijriDaysTrigger extends SeasonTrigger {
  final int? month;
  final List<int> days;
  const HijriDaysTrigger(this.month, this.days);
}

final class HijriMonthTrigger extends SeasonTrigger {
  final int month;
  const HijriMonthTrigger(this.month);
}

T _enum<T extends Enum>(List<T> values, Object? name) =>
    values.asNameMap()[name] ?? (throw FormatException('Unknown $T', name));

Map<String, String> _map(Object? j) => Map<String, String>.from(j as Map);

SeasonTrigger _trigger(Map j) => switch (j['type']) {
  'weekday' => WeekdayTrigger(j['weekday'] as int),
  'hijriDays' => HijriDaysTrigger(j['month'] as int?, [
    for (final d in j['days'] as List) d as int,
  ]),
  'hijriMonth' => HijriMonthTrigger(j['month'] as int),
  final t => throw FormatException('Unknown trigger type', t),
};

final class SeasonCardDef {
  final String id;
  final SeasonLayer layer;
  final SeasonTrigger trigger;
  final bool isFast, night, scholarsDiffer;
  final int? maxCompletionsInWindow;
  final Map<String, String> title;
  final Map<String, String>? body;
  final List<String> references;

  /// Item tags (`prayer`, `quran`) that hide the card while excused, by the
  /// same rule as items.
  final Set<String> tags;

  const SeasonCardDef({
    required this.id,
    required this.layer,
    required this.trigger,
    this.isFast = false,
    this.night = false,
    this.scholarsDiffer = false,
    this.maxCompletionsInWindow,
    this.title = const {},
    this.body,
    this.references = const [],
    this.tags = const {},
  });

  static SeasonCardDef fromJson(Map<String, Object?> j) => SeasonCardDef(
    id: j['id'] as String,
    layer: _enum(SeasonLayer.values, j['layer']),
    trigger: _trigger(j['trigger'] as Map),
    isFast: j['isFast'] as bool? ?? false,
    night: j['night'] as bool? ?? false,
    scholarsDiffer: j['scholarsDiffer'] as bool? ?? false,
    maxCompletionsInWindow: j['maxCompletionsInWindow'] as int?,
    title: _map(j['title']),
    body: j['body'] == null ? null : _map(j['body']),
    references: (j['references'] as List).cast<String>().toList(),
    tags: {...(j['tags'] as List? ?? const []).cast<String>()},
  );
}

final class SeasonPack {
  final List<SeasonCardDef> cards;
  const SeasonPack(this.cards);

  static SeasonPack fromJsonList(List<Map<String, Object?>> l) =>
      SeasonPack([for (final j in l) SeasonCardDef.fromJson(j)]);

  /// One message per broken rule; empty means valid.
  List<String> validate() {
    final errors = <String>[];
    final seen = <String>{};
    for (final c in cards) {
      if (!seen.add(c.id)) errors.add('duplicate id ${c.id}');
      final t = c.trigger;
      if (c.isFast && t is WeekdayTrigger && t.weekday == DateTime.friday) {
        errors.add('${c.id}: never prompt a Friday-only fast (Bukhari 1985)');
      }
      if ((c.title['en'] ?? '').isEmpty || (c.title['ar'] ?? '').isEmpty) {
        errors.add('${c.id}: needs en and ar titles');
      }
      if (c.references.isEmpty) errors.add('${c.id}: needs references');
    }
    return errors;
  }
}
