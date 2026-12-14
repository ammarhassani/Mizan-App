import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Banned everywhere in lib/ (Docs/design/2026-12-14-design-direction.md,
/// "Banned"; plan 04, Global Constraints): Material buttons, controls,
/// containers, sheets, ripples and elevation, and icon fonts. MaterialApp
/// stays as plumbing.
// ponytail: regex scan, not an AST; a string that spells one also trips it.
final banned = RegExp(
  r'\b([A-Z]\w*Button\b|\w*Chip\b|Icons\.|CupertinoIcons\.|Icon\(|Slider|'
  r'Switch|Card\(|AppBar|ListTile|InkWell|InkResponse|Material\(|Tooltip|'
  r'CircularProgressIndicator|elevation|Scaffold|SnackBar|AlertDialog|'
  r'showModalBottomSheet|showDialog|BottomSheet|showDragHandle|'
  r'BottomNavigationBar|NavigationBar)',
);

String _code(String source) => source
    .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')
    .replaceAll(RegExp(r'//.*'), '');

/// True if [source] makes a color outside comments. With [hex] off, a bare
/// 8-digit hex number is not taken for one.
bool definesColor(String source, {bool hex = true}) => RegExp(
  r'\b\w*Color\s*(<[^>]*>)?\s*\(' // Color(, MaterialColor(, Color (
  r'|\b\w*Color\.from\w*\s*\(' // Color.fromARGB(, HSLColor.fromAHSL(
  r'|\bColorSwatch\s*[<(]'
  r'|\b(HSL|HSV)Color\b'
  r'|\b(Cupertino)?Colors\.'
  '${hex ? r'|\b0x[0-9A-Fa-f]{8}\b' : ''}',
).hasMatch(_code(source));

/// Files whose 8-digit hex numbers are not colors, and why.
const notColors = {'notification_service.dart': 'FNV-1a hash constants'};

Iterable<File> _lib() => [
  for (final f in Directory('lib').listSync(recursive: true))
    if (f is File && f.path.endsWith('.dart')) f,
];

void main() {
  test('the scan catches every banned widget and icon font', () {
    for (final s in [
      'ElevatedButton(',
      'FilledButton(',
      'OutlinedButton(',
      'TextButton(',
      'IconButton(',
      'FloatingActionButton(',
      'Slider(',
      'Switch(',
      'Chip(',
      'ChoiceChip(',
      'SegmentedButton<int>(',
      'Card(',
      'AppBar(',
      'ListTile(',
      'showModalBottomSheet(',
      'SnackBar(',
      'BottomNavigationBar(',
      'NavigationBar(',
      'InkWell(',
      'InkResponse(',
      'Icons.add',
      'Icon(x)',
      'CupertinoIcons.add',
      'Scaffold(',
    ]) {
      expect(banned.hasMatch(_code(s)), isTrue, reason: s);
    }
    for (final s in [
      'MaterialApp(',
      'Slab(onTap: f)',
      'Semantics(button: true)',
      'switch (x) {}',
      'splashFactory: NoSplash.splashFactory',
      '// No ElevatedButton here.',
    ]) {
      expect(banned.hasMatch(_code(s)), isFalse, reason: s);
    }
  });

  test('no banned Material widget or icon font anywhere in lib/', () {
    final offenders = {
      for (final f in _lib())
        if (banned.allMatches(_code(f.readAsStringSync())) case final m
            when m.isNotEmpty)
          f.path: [for (final x in m) x[0]],
    };
    expect(offenders, isEmpty);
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
      'SkyColors(a, b, c)',
      'ColorScheme.fromSeed(seedColor: p.accent)',
      'Color mix(Color a, Color b) => Color.lerp(a, b, t)!;',
      'IconData(0xf053e)',
    ]) {
      expect(definesColor(s), isFalse, reason: s);
    }
    expect(definesColor('var h = 0x811c9dc5;', hex: false), isFalse);
    expect(definesColor('Color(1)', hex: false), isTrue);
  });

  test('no color is defined in lib/ outside design/tokens.dart', () {
    final offenders = [
      for (final f in _lib())
        if (f.uri.path != 'lib/design/tokens.dart' &&
            definesColor(
              f.readAsStringSync(),
              hex: !notColors.containsKey(f.uri.pathSegments.last),
            ))
          f.path,
    ];
    expect(offenders, isEmpty);
    expect(File('lib/design/tokens.dart').existsSync(), isTrue);
  });
}
