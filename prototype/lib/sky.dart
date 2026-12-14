import 'dart:math' as math;
import 'dart:ui';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import 'tokens.dart';

export 'tokens.dart' show SkyPeriod;

/// The sky seen through an opening at one instant, and the ink that reads
/// on it: whichever of the two themes' inks holds more contrast where the
/// prayer name sits (see [nameBand]).
class SkyColors {
  const SkyColors(this.top, this.bottom, this.onSky);
  final Color top, bottom, onSky;
}

/// Where the prayer name sits in an opening, as fractions of its height.
const nameBand = [0.35, 0.55, 0.75];

/// WCAG 2.x contrast ratio.
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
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
/// each boundary. [intensity] 0 is a bare recess, 1 the full sky.
// ponytail: linear blend; assumes every period outlasts the 20-minute drift
// (true for Riyadh; revisit for high latitudes).
SkyColors skyAt(
  tz.TZDateTime t,
  PrayerDay day, {
  required Brightness brightness,
  required double intensity,
  required MizanTokens tokens,
}) {
  final pal = tokens.palette(brightness);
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
      );
    }
  }
  // Intensity 0 is a bare recess in the wall.
  Color mix(Color sky) => Color.lerp(pal.wallShade, sky, intensity)!;
  final top = mix(stop.top), bottom = mix(stop.bottom);
  double worst(Color ink) => nameBand
      .map((f) => contrast(ink, Color.lerp(top, bottom, f)!))
      .reduce(math.min);
  final inks = [tokens.light.ink, tokens.dark.ink];
  return SkyColors(
    top,
    bottom,
    worst(inks[0]) >= worst(inks[1]) ? inks[0] : inks[1],
  );
}
