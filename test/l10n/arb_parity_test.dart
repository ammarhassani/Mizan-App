import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String f) =>
    jsonDecode(File('lib/l10n/$f').readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> m) =>
    m.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  final en = _load('app_en.arb');
  final ar = _load('app_ar.arb');

  test('en and ar have the same message keys', () {
    expect(_keys(ar).difference(_keys(en)), isEmpty);
    expect(_keys(en).difference(_keys(ar)), isEmpty);
  });

  test('every import error that changes nothing says so, in both '
      'languages (M3)', () {
    for (final k in _keys(en).where((k) => k.startsWith('import'))) {
      if (!(en[k] as String).endsWith('Nothing was changed.')) continue;
      expect(ar[k] as String, endsWith('لم يتغيّر شيء.'), reason: k);
    }
  });

  test('every Arabic message carries a native-arabic review marker', () {
    for (final k in _keys(ar)) {
      final meta = ar['@$k'] as Map<String, dynamic>?;
      expect(meta?['x-review'], 'native-arabic', reason: k);
    }
  });
}
