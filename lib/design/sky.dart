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
/// Near the poles a boundary can fall before the one ahead of it (Asr after
/// Maghrib less 30 minutes): it is held there, and its period is empty.
List<(tz.TZDateTime, SkyPeriod)> _starts(PrayerDay d) {
  final starts = [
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
  for (var i = 1; i < starts.length; i++) {
    if (starts[i].$1.isBefore(starts[i - 1].$1)) {
      starts[i] = (starts[i - 1].$1, starts[i].$2);
    }
  }
  return starts;
}

SkyPeriod skyPeriodAt(tz.TZDateTime t, PrayerDay day) {
  var period = SkyPeriod.night; // before this day's Fajr: still last night
  for (final (start, p) in _starts(day)) {
    if (t.isBefore(start)) break;
    period = p;
  }
  return period;
}

/// The sky at [t], drifting into each period over the 20 minutes before it
/// begins, at the tokens' sky intensity (0 is a bare recess).
///
/// The drifts are applied one after another, so a period shorter than the
/// drift (pre-dawn near the pole in June) is passed through gently instead
/// of being jumped into halfway.
SkyColors skyAt(
  tz.TZDateTime t,
  PrayerDay day, {
  required Brightness brightness,
  required MizanTokens tokens,
}) {
  final pal = tokens.palette(brightness);
  // Before this day's Fajr: still last night.
  var top = pal.sky[SkyPeriod.night]!.top;
  var bottom = pal.sky[SkyPeriod.night]!.bottom;
  for (final (start, p) in _starts(day)) {
    final left = start.difference(t);
    if (left >= _blend) break; // in order: the rest are later still
    final f = left <= Duration.zero
        ? 1.0
        : 1 - left.inMicroseconds / _blend.inMicroseconds;
    top = Color.lerp(top, pal.sky[p]!.top, f)!;
    bottom = Color.lerp(bottom, pal.sky[p]!.bottom, f)!;
  }
  // Intensity 0 is a bare recess in the wall.
  Color mix(Color sky) => Color.lerp(pal.wallShade, sky, tokens.skyIntensity)!;
  top = mix(top);
  bottom = mix(bottom);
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
