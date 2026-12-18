import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/hadith_refs.dart';

int _count(Object? n) {
  if (n is Map) {
    return (n['references'] is List ? 1 : 0) +
        n.values.fold<int>(0, (a, v) => a + _count(v));
  }
  if (n is List) return n.fold<int>(0, (a, v) => a + _count(v));
  return 0;
}

void main() {
  test('hadith_refs lists every referenced item', () {
    final rows = hadithRows(Directory('.'));
    var expected = 0;
    for (final f in Directory('assets/content')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))) {
      expected += _count(jsonDecode(f.readAsStringSync()));
    }
    expect(expected, greaterThan(0));
    final content = rows.where((r) => r.file.startsWith('assets/'));
    expect(content.length, expected);
    expect(
      rows.any((r) =>
          r.file == 'assets/content/paths/duha.json' &&
          r.reference.contains('Muslim 720')),
      isTrue,
    );
    expect(rows.any((r) => r.key == 'stateHadith'), isTrue);
  });

  test('a scholar or a companion named in a key gets a row', () {
    final refs = {
      for (final r in hadithRows(Directory('.'))) r.key: r.reference,
    };
    expect(refs['stateHope'], allOf(contains('Ibn Baz'), contains('fatwa')));
    expect(refs['stateQuranNote'], contains('Ibn Uthaymeen'));
    expect(refs['stateFourDays'], contains('Ibn Baz'));
    expect(refs['stateStaying'], contains("Majmu' 30/236"));
    expect(refs['muhasabahQuote'], contains('Umar'));
  });

  test('hadith_refs output is deterministic and sorted', () {
    final a = hadithSheet(Directory('.'));
    expect(hadithSheet(Directory('.')), a);
    final lines = a.split('\n').where((l) => l.startsWith('| ')).skip(2).toList();
    expect(lines, [...lines]..sort());
    expect(a, contains('verified source URL | verified by'));
  });

  test('no reference holds a placeholder', () {
    expect(hadithRows(Directory('.')).where((r) => r.reference.contains('{')),
        isEmpty);
  });

  test('the committed sheet is current', () {
    // A Windows checkout (core.autocrlf) may give it CRLF line ends.
    expect(
        File('Docs/release/hadith-check.md')
            .readAsStringSync()
            .replaceAll('\r\n', '\n'),
        hadithSheet(Directory('.')));
  });
}
