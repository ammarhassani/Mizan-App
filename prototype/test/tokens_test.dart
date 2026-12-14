import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_prototype/cards/card_shell.dart' show Look;
import 'package:mizan_prototype/clay/slab.dart';
import 'package:mizan_prototype/sky.dart' show SkyColors, contrast;
import 'package:mizan_prototype/strings.dart';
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
      ...t.withWallTone(WallTone.gypsum).toJson(),
      'skyIntensity': 0.4,
      'density': 'airy',
    });
    expect(edited, isNot(t));
    expect(edited.skyIntensity, 0.4);
    expect(edited.density, Density.airy);
    expect(edited.wallTone, WallTone.gypsum);
    expect(edited.light.wall, WallTone.gypsum.light);
    expect(edited.dark.wallShade, WallTone.gypsum.darkShade);
  });

  test("the default walls and inks are the design's exact values", () {
    final t = MizanTokens.defaults();
    String hex(Color c) => c.toARGB32().toRadixString(16).substring(2);
    expect(
      [
        for (final p in [t.light, t.dark])
          for (final c in [
            p.wall,
            p.wallShade,
            p.ink,
            p.inkSoft,
            p.accent,
            p.onAccent,
          ])
            hex(c),
      ],
      [
        ...['e3d2b4', 'cdb48e', '2b2016', '5e4c39', '2f3c86', 'f3e9d8'],
        ...['1f1914', '2e251c', 'eedfc6', 'b3a189', '4b5bb5', 'eedfc6'],
      ],
    );
    expect(t.wallTone, WallTone.mud);
    expect(
      [
        t.label,
        t.secondary,
        t.body,
        t.title,
        t.display,
        t.hero,
        t.prayerName,
      ].map((s) => s.size),
      [14, 16, 18, 24, 36, 48, 72],
    );
  });

  test('every wall tone keeps text at AA, both themes', () {
    final t = MizanTokens.defaults();
    for (final w in WallTone.values) {
      final tw = t.withWallTone(w);
      for (final p in [tw.light, tw.dark]) {
        final why = '$w ${p == tw.light ? 'light' : 'dark'}';
        expect(contrast(p.ink, p.wall), greaterThanOrEqualTo(4.5), reason: why);
        expect(
          contrast(p.inkSoft, p.wall),
          greaterThanOrEqualTo(4.5),
          reason: why,
        );
        expect(
          contrast(p.onAccent, p.accent),
          greaterThanOrEqualTo(4.5),
          reason: why,
        );
        // The accent slab's edge is its inkSoft outline, not its face (at
        // night the face alone is under 3:1 on the wall): WCAG non-text.
        expect(
          contrast(p.inkSoft, p.wall),
          greaterThanOrEqualTo(3),
          reason: why,
        );
        // Panels and pressed slabs: ink only (inkSoft is not used there).
        expect(
          contrast(p.ink, p.wallShade),
          greaterThanOrEqualTo(4.5),
          reason: why,
        );
        // A slab's edge against the wall: WCAG non-text, 3:1.
        expect(
          contrast(p.inkSoft, p.wallShade),
          greaterThanOrEqualTo(3),
          reason: why,
        );
        // The keyboard focus ring: WCAG non-text, 3:1 on the wall.
        expect(contrast(p.focus, p.wall), greaterThanOrEqualTo(3), reason: why);
      }
    }
  });

  test('the accent slab is outlined in inkSoft, both themes', () {
    final t = MizanTokens.defaults();
    for (final b in Brightness.values) {
      final p = t.palette(b);
      final look = Look(
        t,
        SkyColors(p.wallShade, p.wallShade, p.ink),
        const S(Lang.en),
        b,
      );
      final slab = look.slab('Prayed', () {}, accent: true) as Slab;
      expect(slab.fill, p.accent, reason: b.name);
      expect(slab.edge, p.inkSoft, reason: b.name);
    }
    // The night accent itself is the design's: under 3:1 on the wall.
    expect(contrast(t.dark.accent, t.dark.wall), lessThan(3));
  });

  test('knobs are clamped to their ranges on import', () {
    final t = MizanTokens.fromJson({
      ...MizanTokens.defaults().toJson(),
      'radius': 99,
      'motionSpeed': 0.1,
      'skyIntensity': 3,
    });
    expect(t.radius, 4); // hand-cut plaster: 4 px at most
    expect(t.motionSpeed, 0.5);
    expect(t.skyIntensity, 1);
  });

  test('every kind has its own mark, not just a color', () {
    const kinds = MizanKind.values;
    expect({for (final k in kinds) k.glyph}, hasLength(kinds.length));
  });

  test('no kind is drawn as a tick: an open task must not read as done', () {
    expect(MizanKind.values.map((k) => k.glyph), isNot(contains(Glyph.tick)));
  });

  test('no icon font and no banned Material widget anywhere it shows', () {
    final banned = RegExp(
      r'\b(Icons\.|Icon\(|ElevatedButton|FilledButton|OutlinedButton|'
      r'TextButton|IconButton|Slider|Switch|Chip|ChoiceChip|SegmentedButton|'
      r'Card\(|AppBar|ListTile|InkWell|InkResponse|Material\(|Tooltip|'
      r'CircularProgressIndicator|elevation|Scaffold|SnackBar|AlertDialog|'
      r'showModalBottomSheet|showDialog|BottomSheet|showDragHandle)',
    );
    final files = [
      File('lib/main.dart'),
      File('lib/now_screen.dart'),
      File('lib/scrubber.dart'),
      File('lib/day_view.dart'),
      File('lib/knobs_panel.dart'),
      for (final dir in ['lib/cards', 'lib/clay', 'lib/day'])
        for (final f in Directory(dir).listSync())
          if (f is File && f.path.endsWith('.dart')) f,
    ];
    for (final f in files) {
      final code = f
          .readAsStringSync()
          .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')
          .replaceAll(RegExp(r'//.*'), '');
      expect(banned.allMatches(code).map((m) => m[0]), isEmpty, reason: f.path);
    }
  });

  test('bundled fonts include the defaults', () {
    final t = MizanTokens.defaults();
    expect(arabicFonts, contains(t.arabicFont));
    expect(latinFonts, contains(t.latinFont));
    expect(t.displayFont, 'Reem Kufi');
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final f in [...arabicFonts, ...latinFonts, t.displayFont]) {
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
