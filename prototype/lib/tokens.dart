import 'dart:convert';

import 'package:flutter/material.dart';

/// The one file allowed to define colors (a test enforces it).
///
/// The sky is ambient only: text always sits on `surface`, never on the
/// gradient, so contrast never depends on the time of day.

/// The six skies of a Mizan day. Boundaries: `skyPeriodAt` in sky.dart.
enum SkyPeriod { preDawn, sunrise, day, afternoon, dusk, night }

/// The silhouette a kind draws, so kind never rests on color alone. No
/// kind is a check: a check means done, and an open task is not.
enum KindShape { arch, bar, capsule, leaf, flag }

enum MizanKind {
  prayer(KindShape.arch, Icons.mosque_outlined),
  axiom(KindShape.bar, Icons.work_outline),
  intake(KindShape.capsule, Icons.medication_outlined),
  habit(KindShape.leaf, Icons.eco_outlined),
  task(KindShape.flag, Icons.flag_outlined);

  const MizanKind(this.shape, this.icon);
  final KindShape shape;
  final IconData icon;
}

enum Density {
  compact(0.8),
  regular(1),
  airy(1.25);

  const Density(this.factor);
  final double factor;
}

enum CardStyle { solid, glass, outline }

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

/// Glass cards are the surface at this opacity over a blur: opaque enough
/// that text keeps 4.5:1 over any sky (a test sweeps every period).
const glassAlpha = 0.92;

/// One period's sky: zenith, horizon, and the paper cards are made of.
class SkyStop {
  const SkyStop(this.top, this.bottom, this.surface);
  final Color top, bottom, surface;

  Map<String, Object?> toJson() => {
    'top': _hex(top),
    'bottom': _hex(bottom),
    'surface': _hex(surface),
  };
  factory SkyStop.fromJson(Map<String, Object?> j) =>
      SkyStop(_color(j['top']), _color(j['bottom']), _color(j['surface']));
}

/// Every color for one brightness.
class MizanPalette {
  const MizanPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.inkMuted,
    required this.kinds,
    required this.sky,
  });

  /// The ambient and the cards at sky intensity 0.
  final Color background, surface;

  /// Text on any surface, primary and secondary.
  final Color ink, inkMuted;
  final Map<MizanKind, Color> kinds;
  final Map<SkyPeriod, SkyStop> sky;

  Map<String, Object?> toJson() => {
    'background': _hex(background),
    'surface': _hex(surface),
    'ink': _hex(ink),
    'inkMuted': _hex(inkMuted),
    'kinds': {for (final e in kinds.entries) e.key.name: _hex(e.value)},
    'sky': {for (final e in sky.entries) e.key.name: e.value.toJson()},
  };
  factory MizanPalette.fromJson(Map<String, Object?> j) => MizanPalette(
    background: _color(j['background']),
    surface: _color(j['surface']),
    ink: _color(j['ink']),
    inkMuted: _color(j['inkMuted']),
    kinds: {
      for (final e in (j['kinds'] as Map).entries)
        MizanKind.values.byName(e.key as String): _color(e.value),
    },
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
    required this.radiusSmall,
    required this.radiusMedium,
    required this.radiusLarge,
    required this.cardRadius,
    required this.spacing,
    required this.display,
    required this.title,
    required this.body,
    required this.label,
    required this.quickMs,
    required this.standardMs,
    required this.slowMs,
    required this.rewardMs,
    required this.motionSpeed,
    required this.skyIntensity,
    required this.density,
    required this.cardStyle,
    required this.arabicFont,
    required this.latinFont,
  });

  factory MizanTokens.defaults() => _defaults;

  final MizanPalette light, dark;
  final double radiusSmall, radiusMedium, radiusLarge;

  /// Knob, 8–32.
  final double cardRadius;

  /// Base steps in logical px; read through [space] so density applies.
  final List<double> spacing;
  final TypeStep display, title, body, label;
  final int quickMs, standardMs, slowMs, rewardMs;

  /// Knob, 0.5–1.5: higher is faster.
  final double motionSpeed;

  /// Knob, 0–1: 0 is the neutral theme, 1 the full sky.
  final double skyIntensity;
  final Density density;
  final CardStyle cardStyle;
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

  Map<String, Object?> toJson() => {
    'light': light.toJson(),
    'dark': dark.toJson(),
    'radiusSmall': radiusSmall,
    'radiusMedium': radiusMedium,
    'radiusLarge': radiusLarge,
    'cardRadius': cardRadius,
    'spacing': spacing,
    'display': display.toJson(),
    'title': title.toJson(),
    'body': body.toJson(),
    'label': label.toJson(),
    'quickMs': quickMs,
    'standardMs': standardMs,
    'slowMs': slowMs,
    'rewardMs': rewardMs,
    'motionSpeed': motionSpeed,
    'skyIntensity': skyIntensity,
    'density': density.name,
    'cardStyle': cardStyle.name,
    'arabicFont': arabicFont,
    'latinFont': latinFont,
  };

  factory MizanTokens.fromJson(Map<String, Object?> j) {
    double d(String k) => (j[k] as num).toDouble();
    return MizanTokens(
      light: MizanPalette.fromJson((j['light'] as Map).cast()),
      dark: MizanPalette.fromJson((j['dark'] as Map).cast()),
      radiusSmall: d('radiusSmall'),
      radiusMedium: d('radiusMedium'),
      radiusLarge: d('radiusLarge'),
      cardRadius: d('cardRadius').clamp(8.0, 32.0),
      spacing: [for (final n in j['spacing'] as List) (n as num).toDouble()],
      display: TypeStep.fromJson(j['display']),
      title: TypeStep.fromJson(j['title']),
      body: TypeStep.fromJson(j['body']),
      label: TypeStep.fromJson(j['label']),
      quickMs: j['quickMs'] as int,
      standardMs: j['standardMs'] as int,
      slowMs: j['slowMs'] as int,
      rewardMs: j['rewardMs'] as int,
      motionSpeed: d('motionSpeed').clamp(0.5, 1.5),
      skyIntensity: d('skyIntensity').clamp(0.0, 1.0),
      density: Density.values.byName(j['density'] as String),
      cardStyle: CardStyle.values.byName(j['cardStyle'] as String),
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

// The sky over a desert horizon, zenith to horizon. Pre-dawn carries the
// pale band of true dawn low on the horizon; dusk carries the red twilight
// (shafaq) that is gone by Isha; Asr's light turns the dust gold.
const _light = MizanPalette(
  background: Color(0xFFE8EBF0),
  surface: Color(0xFFFAFBFC),
  ink: Color(0xFF161925),
  inkMuted: Color(0xFF50566A),
  kinds: {
    MizanKind.prayer: Color(0xFF2B45A6), // lapis
    MizanKind.axiom: Color(0xFF5B6475), // slate
    MizanKind.intake: Color(0xFF0D736E), // turquoise jar
    MizanKind.habit: Color(0xFF4D8238), // sage
    MizanKind.task: Color(0xFFA2601B), // ochre
  },
  sky: {
    SkyPeriod.preDawn: SkyStop(
      Color(0xFF1C2252),
      Color(0xFF5E5D92),
      Color(0xFFEEEEF6),
    ),
    SkyPeriod.sunrise: SkyStop(
      Color(0xFF93A6D2),
      Color(0xFFEFBEA2),
      Color(0xFFFBF3EF),
    ),
    SkyPeriod.day: SkyStop(
      Color(0xFF7DB2DE),
      Color(0xFFDDEAF4),
      Color(0xFFF6F9FC),
    ),
    SkyPeriod.afternoon: SkyStop(
      Color(0xFFA3BCD6),
      Color(0xFFEAC283),
      Color(0xFFFCF6EC),
    ),
    SkyPeriod.dusk: SkyStop(
      Color(0xFF3C336E),
      Color(0xFFD8825A),
      Color(0xFFF6EFF2),
    ),
    SkyPeriod.night: SkyStop(
      Color(0xFF0B132E),
      Color(0xFF1B2747),
      Color(0xFFE8EAF2),
    ),
  },
);

// Dark deepens every stop; cards stay a step lighter than the night.
const _dark = MizanPalette(
  background: Color(0xFF0E1016),
  surface: Color(0xFF191C24),
  ink: Color(0xFFECEEF3),
  inkMuted: Color(0xFFA3A9B9),
  kinds: {
    MizanKind.prayer: Color(0xFFA9BCFF),
    MizanKind.axiom: Color(0xFF98A0B0),
    MizanKind.intake: Color(0xFF5CC2B9),
    MizanKind.habit: Color(0xFF8DBA63),
    MizanKind.task: Color(0xFFE0A257),
  },
  sky: {
    SkyPeriod.preDawn: SkyStop(
      Color(0xFF0B0E2A),
      Color(0xFF282853),
      Color(0xFF181A33),
    ),
    SkyPeriod.sunrise: SkyStop(
      Color(0xFF212B4C),
      Color(0xFF583C48),
      Color(0xFF211E2B),
    ),
    SkyPeriod.day: SkyStop(
      Color(0xFF0F2741),
      Color(0xFF1E4160),
      Color(0xFF15212F),
    ),
    SkyPeriod.afternoon: SkyStop(
      Color(0xFF1E2937),
      Color(0xFF523E1E),
      Color(0xFF211D18),
    ),
    SkyPeriod.dusk: SkyStop(
      Color(0xFF1A1435),
      Color(0xFF5C2F20),
      Color(0xFF201924),
    ),
    SkyPeriod.night: SkyStop(
      Color(0xFF04070F),
      Color(0xFF0B1226),
      Color(0xFF141A2B),
    ),
  },
);

const _defaults = MizanTokens(
  light: _light,
  dark: _dark,
  radiusSmall: 8,
  radiusMedium: 14,
  radiusLarge: 22,
  cardRadius: 24,
  spacing: [0, 4, 8, 12, 16, 24, 32, 48, 64],
  // ~1.3 ratio from 13: label, body, title, display.
  display: TypeStep(36, 1.1, 1.45),
  title: TypeStep(22, 1.25, 1.55),
  body: TypeStep(17, 1.45, 1.75),
  label: TypeStep(13, 1.3, 1.6),
  quickMs: 160,
  standardMs: 280,
  slowMs: 480,
  rewardMs: 900,
  motionSpeed: 1,
  skyIntensity: 1,
  density: Density.regular,
  cardStyle: CardStyle.solid,
  arabicFont: 'IBM Plex Sans Arabic',
  latinFont: 'IBM Plex Sans',
);
