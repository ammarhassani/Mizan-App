import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

const _root = '../../assets/content/copy';

Map<String, Object?> _json(String f) =>
    (jsonDecode(File('$_root/$f.json').readAsStringSync()) as Map).cast();

/// The quoted ids in the code after each [at] match in an engine source file.
Set<String> _ids(String file, RegExp at) => {
  for (final m in at.allMatches(File(file).readAsStringSync()))
    for (final q in RegExp(r"'([\w.]+)'").allMatches(m[1]!)) q[1]!,
};

Set<String> _holes(String s) => {
  for (final m in RegExp(r'\{(\w+)\}').allMatches(s)) m[1]!,
};

/// Arabic without harakat or tatweel, so a scan is not dodged by a shadda.
String _bare(String s) => s.replaceAll(RegExp('[ً-ْـ]'), '');

void main() {
  final copy = CopyPack.fromJson({
    'notifications': _json('notifications'),
    'facts': _json('facts'),
  });
  // The follow-up reuses its reminder's templateId (only the id gets
  // ':followup'). `muhasabah` arrives with plan 04 Task 1 (ruling R3).
  final notifyIds = {
    ..._ids(
      'lib/src/notify/notification_plan.dart',
      RegExp(r'templateId: ([^,]+),'),
    ),
    'muhasabah',
  };
  final factIds = _ids(
    'lib/src/insight/reward_facts.dart',
    RegExp(r'RewardFact\(([^,]+),'),
  );
  const placeholders = {
    'reminder.named': {'name'},
    'reminder.generic': <String>{},
    'task.upcoming': {'name'},
    'adhan': {'prayer'},
    'digest': {'count', 'names'},
    'axiom.start': {'name'},
    'muhasabah': <String>{},
    'rungDone': {'rung'},
    'stepReached': {'step', 'of'},
    'bestRun': {'run'},
    'countSinceRamadan': {'n'},
    'countSinceMonth': {'n'},
  };
  final all = [
    for (final MapEntry(:key, :value) in copy.rotations.entries)
      for (final v in value) (key, v),
    for (final MapEntry(:key, :value) in copy.facts.entries) (key, value),
  ];

  test('every engine templateId has its copy, and nothing else', () {
    expect(notifyIds, {
      'reminder.named',
      'reminder.generic',
      'task.upcoming',
      'adhan',
      'digest',
      'axiom.start',
      'muhasabah',
    });
    expect(factIds, {
      'rungDone',
      'stepReached',
      'bestRun',
      'countSinceRamadan',
      'countSinceMonth',
    });
    expect(copy.rotations.keys.toSet(), notifyIds);
    expect(copy.facts.keys.toSet(), factIds);
    expect(copy.validate(), isEmpty);
    for (final MapEntry(:key, :value) in copy.rotations.entries) {
      expect(value.length, greaterThanOrEqualTo(3), reason: key);
    }
  });

  test('every text has exactly its template\'s placeholders (RF 5)', () {
    expect(all, isNotEmpty);
    for (final (id, t) in all) {
      for (final s in [t['en']!, t['ar']!]) {
        expect(_holes(s), placeholders[id], reason: '$id: $s');
        expect(s.replaceAll(RegExp(r'\{\w+\}'), ''), isNot(contains('{')));
        expect(s.replaceAll(RegExp(r'\{\w+\}'), ''), isNot(contains('}')));
      }
    }
  });

  test('the lock-screen reminder names nothing (red line 4)', () {
    final generic = copy.rotations['reminder.generic'] ?? const [];
    expect(generic, isNotEmpty);
    final medical = RegExp(
      r'medic|dose|pill|tablet|drug|دواء|جرعة|حبة|علاج',
      caseSensitive: false,
    );
    for (final v in generic) {
      for (final s in v.values) {
        expect(s, isNot(contains('{name}')));
        expect(medical.hasMatch(_bare(s)), isFalse, reason: s);
      }
    }
  });

  test('no shame, urgency, promise or self-praise words (red lines 3, 6)', () {
    final banned = RegExp(
      r"\blate\b|overdue|missed|don.t break|at risk|streak|hurry|urgent"
      r'|last chance|don.t miss|accepted|hasanat|reward|points|well done'
      r'|great job|proud|amazing'
      r'|متأخر|فاتك|فاتت|لا تقطع|تأخرت|خسرت|سلسلة|عاجل|أسرع|لا تفوت'
      r'|تقبل|حسنات|ثواب|نقاط|أحسنت|فخور|رائع',
      caseSensitive: false,
    );
    for (final (id, t) in all) {
      for (final s in t.values) {
        expect(banned.hasMatch(_bare(s)), isFalse, reason: '$id: $s');
      }
    }
  });

  test('every fact credits Allah\'s enabling (spec §6.10)', () {
    expect(copy.facts, isNotEmpty);
    for (final MapEntry(:key, value: t) in copy.facts.entries) {
      expect(
        t['en'],
        matches(
          RegExp(r"Alhamdulillah|by Allah's grace", caseSensitive: false),
        ),
        reason: key,
      );
      expect(
        _bare(t['ar']!),
        matches(RegExp('الحمد لله|بتوفيق الله')),
        reason: key,
      );
    }
  });
}
