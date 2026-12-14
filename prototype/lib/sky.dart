import 'dart:ui';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import 'tokens.dart';

export 'tokens.dart' show SkyPeriod;

/// The ambient at one instant. The gradient carries no text: put text on
/// [surface] in [onSurface] / [onSurfaceMuted].
class SkyColors {
  const SkyColors(
    this.top,
    this.bottom,
    this.surface,
    this.onSurface,
    this.onSurfaceMuted,
  );
  final Color top, bottom, surface, onSurface, onSurfaceMuted;
}

const _blend = Duration(minutes: 20);

/// Where each sky begins across one Mizan day, in order (ends at next Fajr).
List<(tz.TZDateTime, SkyPeriod)> _starts(PrayerDay d) => [
  (d.start[PrayerId.fajr]!, SkyPeriod.preDawn),
  (d.sunrise, SkyPeriod.sunrise),
  (d.sunrise.add(const Duration(minutes: 45)), SkyPeriod.day),
  (d.start[PrayerId.asr]!, SkyPeriod.afternoon),
  (
    d.start[PrayerId.maghrib]!.subtract(const Duration(minutes: 30)),
    SkyPeriod.dusk,
  ),
  (d.start[PrayerId.isha]!, SkyPeriod.night),
  (d.nextFajr, SkyPeriod.preDawn),
];

SkyPeriod skyPeriodAt(tz.TZDateTime t, PrayerDay day) {
  var period = SkyPeriod.night; // before this day's Fajr: still last night
  for (final (start, p) in _starts(day)) {
    if (t.isBefore(start)) break;
    period = p;
  }
  return period;
}

/// The sky at [t], drifting into the next period over the 20 minutes before
/// each boundary. [intensity] 0 is the neutral theme, 1 the full sky.
// ponytail: linear blend; assumes every period outlasts the 20-minute drift
// (true for Riyadh; revisit for high latitudes).
SkyColors skyAt(
  tz.TZDateTime t,
  PrayerDay day, {
  required Brightness brightness,
  required double intensity,
  MizanTokens? tokens,
}) {
  final pal = (tokens ?? MizanTokens.defaults()).palette(brightness);
  var stop = pal.sky[skyPeriodAt(t, day)]!;
  final next = _starts(day).where((s) => t.isBefore(s.$1)).firstOrNull;
  if (next != null) {
    final left = next.$1.difference(t);
    if (left < _blend) {
      final f = 1 - left.inMicroseconds / _blend.inMicroseconds;
      final to = pal.sky[next.$2]!;
      stop = SkyStop(
        Color.lerp(stop.top, to.top, f)!,
        Color.lerp(stop.bottom, to.bottom, f)!,
        Color.lerp(stop.surface, to.surface, f)!,
      );
    }
  }
  Color mix(Color neutral, Color sky) => Color.lerp(neutral, sky, intensity)!;
  return SkyColors(
    mix(pal.background, stop.top),
    mix(pal.background, stop.bottom),
    mix(pal.surface, stop.surface),
    pal.ink,
    pal.inkMuted,
  );
}
