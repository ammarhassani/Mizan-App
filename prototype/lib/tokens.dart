import 'dart:convert';

import 'package:flutter/widgets.dart';

/// The one file allowed to define colors (a test enforces it).
///
/// Clay and Sky (Docs/design/2026-12-14-design-direction.md): the screen is
/// a sun-dried plaster wall. The sky shows only inside a prayer opening, so
/// text on the wall never depends on the time of day.

/// The six skies of a Mizan day. Boundaries: `skyPeriodAt` in sky.dart.
enum SkyPeriod { preDawn, sunrise, day, afternoon, dusk, night }

/// What a mark draws, cut into the plaster (clay/marks.dart). Kinds differ
/// by shape, never by color; no kind is a tick (a tick means done, and an
/// open task is not).
enum Glyph { opening, beam, diamond, frond, pennant, tick, back, knobs }

enum MizanKind {
  prayer(Glyph.opening),
  axiom(Glyph.beam),
  intake(Glyph.diamond),
  habit(Glyph.frond),
  task(Glyph.pennant);

  const MizanKind(this.glyph);
  final Glyph glyph;
}

enum Density {
  compact(0.8),
  regular(1),
  airy(1.25);

  const Density(this.factor);
  final double factor;
}

/// Knob: the plaster. Mud is the design's own pair; the other two are there
/// to compare against it (lime-washed gypsum, At-Turaif's redder earth).
enum WallTone {
  mud(
    Color(0xFFE3D2B4),
    Color(0xFFCDB48E),
    Color(0xFF1F1914),
    Color(0xFF2E251C),
  ),
  gypsum(
    Color(0xFFEBE1CF),
    Color(0xFFD6C6A8),
    Color(0xFF1C1915),
    Color(0xFF2B2620),
  ),
  redEarth(
    Color(0xFFDCBFA0),
    Color(0xFFC9A47F),
    Color(0xFF231813),
    Color(0xFF33241B),
  );

  const WallTone(this.light, this.lightShade, this.dark, this.darkShade);
  final Color light, lightShade, dark, darkShade;
}

const arabicFonts = ['IBM Plex Sans Arabic', 'Readex Pro', 'Noto Naskh Arabic'];
const latinFonts = ['IBM Plex Sans', 'Readex Pro', 'Noto Serif'];

/// The Latin face that pairs with each Arabic one.
const latinFor = {
  'IBM Plex Sans Arabic': 'IBM Plex Sans',
  'Readex Pro': 'Readex Pro',
  'Noto Naskh Arabic': 'Noto Serif',
};

/// No scrim behind the knobs sheet, so the look stays visible.
const noScrim = Color(0x00000000);

/// One period's sky, zenith to horizon.
class SkyStop {
  const SkyStop(this.top, this.bottom);
  final Color top, bottom;

  Map<String, Object?> toJson() => {'top': _hex(top), 'bottom': _hex(bottom)};
  factory SkyStop.fromJson(Map<String, Object?> j) =>
      SkyStop(_color(j['top']), _color(j['bottom']));
}

/// Every color for one brightness: the wall, what is written on it, the one
/// accent, and the skies seen through openings.
class MizanPalette {
  const MizanPalette({
    required this.wall,
    required this.wallShade,
    required this.ink,
    required this.inkSoft,
    required this.accent,
    required this.onAccent,
    required this.sky,
  });

  /// The screen; carved recesses, pressed slabs and panels.
  final Color wall, wallShade;

  /// Text and marks, primary and secondary. On [wallShade] use [ink] only:
  /// [inkSoft] there is under 4.5:1 in the light theme.
  final Color ink, inkSoft;

  /// One primary action at a time; text on it.
  final Color accent, onAccent;
  final Map<SkyPeriod, SkyStop> sky;

  /// The keyboard focus ring: [accent] on a light wall, [ink] on the night
  /// wall, where the accent is under 3:1.
  Color get focus => wall.computeLuminance() < 0.2 ? ink : accent;

  Map<String, Object?> toJson() => {
    'wall': _hex(wall),
    'wallShade': _hex(wallShade),
    'ink': _hex(ink),
    'inkSoft': _hex(inkSoft),
    'accent': _hex(accent),
    'onAccent': _hex(onAccent),
    'sky': {for (final e in sky.entries) e.key.name: e.value.toJson()},
  };
  factory MizanPalette.fromJson(Map<String, Object?> j) => MizanPalette(
    wall: _color(j['wall']),
    wallShade: _color(j['wallShade']),
    ink: _color(j['ink']),
    inkSoft: _color(j['inkSoft']),
    accent: _color(j['accent']),
    onAccent: _color(j['onAccent']),
    sky: {
      for (final e in (j['sky'] as Map).entries)
        SkyPeriod.values.byName(e.key as String): SkyStop.fromJson(
          (e.value as Map).cast<String, Object?>(),
        ),
    },
  );
}

/// One step of the type scale. Arabic gets its own, taller line height:
/// its marks rise above and fall below the Latin band.
class TypeStep {
  const TypeStep(this.size, this.latinHeight, this.arabicHeight);
  final double size, latinHeight, arabicHeight;

  List<double> toJson() => [size, latinHeight, arabicHeight];
  factory TypeStep.fromJson(Object? j) {
    final l = (j as List).cast<num>();
    return TypeStep(l[0].toDouble(), l[1].toDouble(), l[2].toDouble());
  }
}

class MizanTokens {
  const MizanTokens({
    required this.light,
    required this.dark,
    required this.radius,
    required this.spacing,
    required this.label,
    required this.secondary,
    required this.body,
    required this.title,
    required this.display,
    required this.hero,
    required this.prayerName,
    required this.quickMs,
    required this.standardMs,
    required this.slowMs,
    required this.rewardMs,
    required this.motionSpeed,
    required this.skyIntensity,
    required this.density,
    required this.wallTone,
    required this.displayFont,
    required this.arabicFont,
    required this.latinFont,
  });

  factory MizanTokens.defaults() => _defaults;

  final MizanPalette light, dark;

  /// Hand-cut plaster: 4 px at most, and no pills.
  final double radius;

  /// Base steps in logical px; read through [space] so density applies.
  final List<double> spacing;

  /// The scale 14 / 16 / 18 / 24 / 36 / 48 / 72: the status line and the
  /// scrubber, secondary lines, body, the English prayer name, the smaller
  /// title, the one title on Now, the prayer name.
  final TypeStep label, secondary, body, title, display, hero, prayerName;
  final int quickMs, standardMs, slowMs, rewardMs;

  /// Knob, 0.5–1.5: higher is faster.
  final double motionSpeed;

  /// Knob, 0–1: how much sky shows in an opening; 0 is a bare recess.
  final double skyIntensity;
  final Density density;

  /// Knob; [light] and [dark] carry its walls (see [withWallTone]).
  final WallTone wallTone;

  /// Prayer names and the one title on Now; not a knob.
  final String displayFont;

  /// Knob: the text face; the Latin one follows it.
  final String arabicFont, latinFont;

  MizanPalette palette(Brightness b) => b == Brightness.dark ? dark : light;
  double space(int step) => spacing[step] * density.factor;

  Duration _ms(int ms) => Duration(milliseconds: (ms / motionSpeed).round());
  Duration get quick => _ms(quickMs);
  Duration get standard => _ms(standardMs);
  Duration get slow => _ms(slowMs);

  /// The spec caps the reward moment at one second, whatever the speed.
  Duration get reward => _ms(rewardMs) > const Duration(seconds: 1)
      ? const Duration(seconds: 1)
      : _ms(rewardMs);

  /// Every animation duration goes through here: reduce motion means none.
  Duration motion(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;

  /// These tokens on [w]'s walls, both themes.
  MizanTokens withWallTone(WallTone w) {
    final j = toJson();
    return MizanTokens.fromJson({
      ...j,
      'wallTone': w.name,
      'light': {
        ...(j['light'] as Map).cast<String, Object?>(),
        'wall': _hex(w.light),
        'wallShade': _hex(w.lightShade),
      },
      'dark': {
        ...(j['dark'] as Map).cast<String, Object?>(),
        'wall': _hex(w.dark),
        'wallShade': _hex(w.darkShade),
      },
    });
  }

  Map<String, Object?> toJson() => {
    'light': light.toJson(),
    'dark': dark.toJson(),
    'radius': radius,
    'spacing': spacing,
    'label': label.toJson(),
    'secondary': secondary.toJson(),
    'body': body.toJson(),
    'title': title.toJson(),
    'display': display.toJson(),
    'hero': hero.toJson(),
    'prayerName': prayerName.toJson(),
    'quickMs': quickMs,
    'standardMs': standardMs,
    'slowMs': slowMs,
    'rewardMs': rewardMs,
    'motionSpeed': motionSpeed,
    'skyIntensity': skyIntensity,
    'density': density.name,
    'wallTone': wallTone.name,
    'displayFont': displayFont,
    'arabicFont': arabicFont,
    'latinFont': latinFont,
  };

  factory MizanTokens.fromJson(Map<String, Object?> j) {
    double d(String k) => (j[k] as num).toDouble();
    return MizanTokens(
      light: MizanPalette.fromJson((j['light'] as Map).cast()),
      dark: MizanPalette.fromJson((j['dark'] as Map).cast()),
      radius: d('radius').clamp(0.0, 4.0),
      spacing: [for (final n in j['spacing'] as List) (n as num).toDouble()],
      label: TypeStep.fromJson(j['label']),
      secondary: TypeStep.fromJson(j['secondary']),
      body: TypeStep.fromJson(j['body']),
      title: TypeStep.fromJson(j['title']),
      display: TypeStep.fromJson(j['display']),
      hero: TypeStep.fromJson(j['hero']),
      prayerName: TypeStep.fromJson(j['prayerName']),
      quickMs: j['quickMs'] as int,
      standardMs: j['standardMs'] as int,
      slowMs: j['slowMs'] as int,
      rewardMs: j['rewardMs'] as int,
      motionSpeed: d('motionSpeed').clamp(0.5, 1.5),
      skyIntensity: d('skyIntensity').clamp(0.0, 1.0),
      density: Density.values.byName(j['density'] as String),
      wallTone: WallTone.values.byName(j['wallTone'] as String),
      displayFont: j['displayFont'] as String,
      arabicFont: j['arabicFont'] as String,
      latinFont: j['latinFont'] as String,
    );
  }

  // ponytail: equality by JSON; fine for a knobs panel, not for hot paths.
  @override
  bool operator ==(Object other) =>
      other is MizanTokens &&
      jsonEncode(other.toJson()) == jsonEncode(toJson());
  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}

String _hex(Color c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0')}';
Color _color(Object? s) =>
    Color(int.parse((s as String).substring(1), radix: 16));

// The sky over a desert horizon, zenith to horizon, seen through an
// opening. Pre-dawn carries the pale band of true dawn low on the horizon;
// dusk carries the red twilight (shafaq) that is gone by Isha; Asr's light
// turns the dust gold.
const _light = MizanPalette(
  wall: Color(0xFFE3D2B4), // sunlit mud plaster
  wallShade: Color(0xFFCDB48E),
  ink: Color(0xFF2B2016), // palm-wood brown
  inkSoft: Color(0xFF5E4C39),
  accent: Color(0xFF2F3C86), // Asiri / Sadu indigo
  onAccent: Color(0xFFF3E9D8),
  sky: {
    SkyPeriod.preDawn: SkyStop(Color(0xFF1C2252), Color(0xFF5E5D92)),
    SkyPeriod.sunrise: SkyStop(Color(0xFF93A6D2), Color(0xFFEFBEA2)),
    SkyPeriod.day: SkyStop(Color(0xFF7DB2DE), Color(0xFFDDEAF4)),
    SkyPeriod.afternoon: SkyStop(Color(0xFFA3BCD6), Color(0xFFEAC283)),
    SkyPeriod.dusk: SkyStop(Color(0xFF3C336E), Color(0xFFB8643F)),
    SkyPeriod.night: SkyStop(Color(0xFF0B132E), Color(0xFF1B2747)),
  },
);

// Night: the same skies, deepened.
const _dark = MizanPalette(
  wall: Color(0xFF1F1914), // plaster at night
  wallShade: Color(0xFF2E251C),
  ink: Color(0xFFEEDFC6), // lamp-lit plaster
  inkSoft: Color(0xFFB3A189),
  // Indigo dyed deep, lamp-lit plaster on it. On the night wall it is under
  // 3:1, so every slab carries an inkSoft outline (6.9:1).
  accent: Color(0xFF4B5BB5),
  onAccent: Color(0xFFEEDFC6),
  sky: {
    SkyPeriod.preDawn: SkyStop(Color(0xFF0B0E2A), Color(0xFF282853)),
    SkyPeriod.sunrise: SkyStop(Color(0xFF212B4C), Color(0xFF583C48)),
    SkyPeriod.day: SkyStop(Color(0xFF0F2741), Color(0xFF1E4160)),
    SkyPeriod.afternoon: SkyStop(Color(0xFF1E2937), Color(0xFF523E1E)),
    SkyPeriod.dusk: SkyStop(Color(0xFF1A1435), Color(0xFF5C2F20)),
    SkyPeriod.night: SkyStop(Color(0xFF04070F), Color(0xFF0B1226)),
  },
);

const _defaults = MizanTokens(
  light: _light,
  dark: _dark,
  radius: 3,
  spacing: [0, 4, 8, 12, 16, 24, 32, 48, 64],
  // The classical progression (Bringhurst): 14 16 18 24 36 48 72.
  label: TypeStep(14, 1.35, 1.6),
  secondary: TypeStep(16, 1.4, 1.65),
  body: TypeStep(18, 1.45, 1.7),
  title: TypeStep(24, 1.25, 1.55),
  display: TypeStep(36, 1.15, 1.45),
  hero: TypeStep(48, 1.1, 1.4),
  prayerName: TypeStep(72, 1.0, 1.3),
  quickMs: 160,
  standardMs: 280,
  slowMs: 480,
  rewardMs: 900,
  motionSpeed: 1,
  skyIntensity: 1,
  density: Density.regular,
  wallTone: WallTone.mud,
  displayFont: 'Reem Kufi',
  arabicFont: 'Readex Pro',
  latinFont: 'Readex Pro',
);
