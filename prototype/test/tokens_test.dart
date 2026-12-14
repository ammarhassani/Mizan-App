import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_prototype/tokens.dart';

void main() {
  test('tokens survive a JSON round trip with value equality', () {
    final t = MizanTokens.defaults();
    final back = MizanTokens.fromJson(
      jsonDecode(jsonEncode(t.toJson())) as Map<String, Object?>,
    );
    expect(back, t);
    expect(back.hashCode, t.hashCode);

    final edited = MizanTokens.fromJson({
      ...t.toJson(),
      'skyIntensity': 0.4,
      'density': 'airy',
      'cardStyle': 'glass',
    });
    expect(edited, isNot(t));
    expect(edited.skyIntensity, 0.4);
    expect(edited.density, Density.airy);
    expect(edited.cardStyle, CardStyle.glass);
  });

  test('knobs are clamped to their ranges on import', () {
    final t = MizanTokens.fromJson({
      ...MizanTokens.defaults().toJson(),
      'cardRadius': 99,
      'motionSpeed': 0.1,
      'skyIntensity': 3,
    });
    expect(t.cardRadius, 32);
    expect(t.motionSpeed, 0.5);
    expect(t.skyIntensity, 1);
  });

  test('every kind has its own shape and icon, not just a color', () {
    const kinds = MizanKind.values;
    expect({for (final k in kinds) k.shape}, hasLength(kinds.length));
    expect({for (final k in kinds) k.icon}, hasLength(kinds.length));
  });

  test('bundled fonts include the defaults', () {
    final t = MizanTokens.defaults();
    expect(arabicFonts, contains(t.arabicFont));
    expect(latinFonts, contains(t.latinFont));
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final f in [...arabicFonts, ...latinFonts]) {
      expect(pubspec, contains('family: $f'), reason: f);
    }
  });

  test('no color is defined in lib/ outside tokens.dart', () {
    final literal = RegExp(r'\bColor(\(|\.from)|\b(Cupertino)?Colors\.');
    final offenders = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            f.uri.pathSegments.last != 'tokens.dart' &&
            literal.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(offenders, isEmpty);
  });
}
