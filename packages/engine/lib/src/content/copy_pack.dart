import '../core/civil_date.dart';

/// Scholar-reviewed content: a misspelt key must fail, not vanish (R89).
Map _strict(Object? j, Set<String> keys) {
  final m = j as Map;
  final extra = m.keys.where((k) => k != 'x-review' && !keys.contains(k));
  if (extra.isNotEmpty) throw FormatException('Unknown keys $extra', m);
  return m;
}

Map<String, String> _text(Object? j) => Map<String, String>.from(j as Map);

bool _both(Map<String, String> t) =>
    (t['en'] ?? '').isNotEmpty && (t['ar'] ?? '').isNotEmpty;

/// Bilingual app copy: notification rotations, reward facts, and the
/// custom-path and season extras. Every text is `{en, ar}`.
final class CopyPack {
  final Map<String, List<Map<String, String>>> rotations;
  final Map<String, Map<String, String>> facts;
  final Map<String, String> customRung, customStep, scholarsDiffer, freshStart;
  const CopyPack({
    this.rotations = const {},
    this.facts = const {},
    this.customRung = const {},
    this.customStep = const {},
    this.scholarsDiffer = const {},
    this.freshStart = const {},
  });

  /// [files] is keyed `notifications`, `facts`, `paths`, `seasons`.
  static CopyPack fromJson(Map<String, Map<String, Object?>> files) {
    final n = _strict(files['notifications'] ?? const {}, const {'rotations'});
    final f = _strict(files['facts'] ?? const {}, const {'facts'});
    final p = _strict(files['paths'] ?? const {}, const {
      'customRung',
      'customStep',
    });
    final s = _strict(files['seasons'] ?? const {}, const {
      'scholarsDiffer',
      'freshStart',
    });
    Map<String, String> one(Map m, String k) =>
        m[k] == null ? const {} : _text(m[k]);
    return CopyPack(
      rotations: {
        for (final e in ((n['rotations'] ?? const {}) as Map).entries)
          e.key as String: [for (final v in e.value as List) _text(v)],
      },
      facts: {
        for (final e in ((f['facts'] ?? const {}) as Map).entries)
          e.key as String: _text(e.value),
      },
      customRung: one(p, 'customRung'),
      customStep: one(p, 'customStep'),
      scholarsDiffer: one(s, 'scholarsDiffer'),
      freshStart: one(s, 'freshStart'),
    );
  }

  /// One message per broken rule; empty means valid.
  List<String> validate() {
    final errors = <String>[];
    rotations.forEach((id, vs) {
      if (vs.isEmpty) errors.add('$id: no variants');
      if (!vs.every(_both)) errors.add('$id: every variant needs en and ar');
    });
    facts.forEach((id, t) {
      if (!_both(t)) errors.add('fact $id: needs en and ar');
    });
    for (final (name, t) in [
      ('customRung', customRung),
      ('customStep', customStep),
      ('scholarsDiffer', scholarsDiffer),
      ('freshStart', freshStart),
    ]) {
      if (t.isNotEmpty && !_both(t)) errors.add('$name: needs en and ar');
    }
    return errors;
  }

  /// The variant for [day]: deterministic, changes daily; timing never
  /// varies (spec §6.14).
  Map<String, String> rotation(String templateId, CivilDate day) {
    final vs = rotations[templateId];
    if (vs == null || vs.isEmpty) {
      throw ArgumentError.value(templateId, 'templateId', 'no variants');
    }
    return vs[CivilDate(2000, 1, 1).daysUntil(day) % vs.length];
  }
}
