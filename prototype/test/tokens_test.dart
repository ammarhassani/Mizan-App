import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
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

  test('no kind is drawn as a check: an open task must not read as done', () {
    expect(KindShape.values.map((s) => s.name), isNot(contains('tick')));
    expect(MizanKind.task.icon, isNot(Icons.task_alt));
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

  test('the color scan catches every way to make a color', () {
    for (final s in [
      'Color(0xFF000000)',
      'Color (1)',
      'Color.fromARGB(255, 0, 0, 0)',
      'Color.fromRGBO(0, 0, 0, 1)',
      'MaterialColor(1, {})',
      'MaterialAccentColor(1, {})',
      'ColorSwatch(1, {})',
      'ColorSwatch<int>(1, {})',
      'HSLColor.fromAHSL(1, 0, 0, 0)',
      'HSVColor.fromAHSV(1, 0, 0, 0)',
      'HSVColor.lerp(a, b, t)',
      'Colors.red',
      'CupertinoColors.white',
      'const accent = 0xFF112233;',
    ]) {
      expect(definesColor(s), isTrue, reason: s);
    }
    for (final s in [
      '// Never Colors.red here.',
      '/// Like Color(0xFF000000), but from tokens.',
      '/* MaterialColor(1, {}) */',
      'SkyColors(a, b, c, d, e)',
      'ColorScheme.fromSeed(seedColor: p.kinds[k]!)',
      'Color mix(Color a, Color b) => Color.lerp(a, b, t)!;',
      'IconData(0xf053e)',
    ]) {
      expect(definesColor(s), isFalse, reason: s);
    }
  });

  test('no color is defined in lib/ outside tokens.dart', () {
    final offenders = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            f.uri.pathSegments.last != 'tokens.dart' &&
            definesColor(f.readAsStringSync()))
          f.path,
    ];
    expect(offenders, isEmpty);
  });

  testWidgets('reduce motion turns every duration to zero', (tester) async {
    final t = MizanTokens.defaults();
    Future<Duration> under(bool reduce) async {
      late Duration d;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: Builder(
            builder: (c) {
              d = t.motion(c, t.slow);
              return const SizedBox();
            },
          ),
        ),
      );
      return d;
    }

    expect(await under(true), Duration.zero);
    expect(await under(false), t.slow);
  });
}

/// True if [source] makes a color outside comments.
// ponytail: regex scan, not an AST; strings that spell a color also trip it.
bool definesColor(String source) {
  final code = source
      .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')
      .replaceAll(RegExp(r'//.*'), '');
  return RegExp(
    r'\b\w*Color\s*(<[^>]*>)?\s*\(' // Color(, MaterialColor(, Color (
    r'|\b\w*Color\.from\w*\s*\(' // Color.fromARGB(, HSLColor.fromAHSL(
    r'|\bColorSwatch\s*[<(]'
    r'|\b(HSL|HSV)Color\b'
    r'|\b(Cupertino)?Colors\.'
    r'|\b0x[0-9A-Fa-f]{8}\b',
  ).hasMatch(code);
}
