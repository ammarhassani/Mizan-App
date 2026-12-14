import 'dart:math' as math;

import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/sky.dart';
import 'package:mizan_prototype/tokens.dart';
import 'package:timezone/timezone.dart' as tz;

/// WCAG 2.x contrast ratio; computeLuminance is the WCAG relative luminance.
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  late PrayerDay day;
  setUpAll(() {
    initEngineTimeZones();
    day = fixtureClock.prayerDay(fixtureDay);
  });

  tz.TZDateTime at(int d, int h, int m) =>
      tz.TZDateTime(tz.getLocation('Asia/Riyadh'), 2026, 12, d, h, m);

  final tokens = MizanTokens.defaults();
  const brightnesses = Brightness.values;
  const intensities = [0.0, 0.5, 1.0];

  List<tz.TZDateTime> boundaries() => [
    day.start[PrayerId.fajr]!,
    day.sunrise,
    day.sunrise.add(const Duration(minutes: 45)),
    day.start[PrayerId.asr]!,
    day.start[PrayerId.maghrib]!.subtract(const Duration(minutes: 30)),
    day.start[PrayerId.isha]!,
    day.nextFajr,
  ];

  test('Riyadh 2026-12-14 prayer times the boundaries rest on', () {
    expect(day.start[PrayerId.fajr], at(14, 5, 6));
    expect(day.sunrise, at(14, 6, 29));
    expect(day.start[PrayerId.asr], at(14, 14, 47));
    expect(day.start[PrayerId.maghrib], at(14, 17, 6));
    expect(day.start[PrayerId.isha], at(14, 18, 36));
    expect(day.nextFajr, at(15, 5, 6));
  });

  test('period boundaries for Riyadh 2026-12-14', () {
    final cases = {
      at(14, 5, 5): SkyPeriod.night, // before Fajr: still last night
      at(14, 5, 6): SkyPeriod.preDawn, // Fajr
      at(14, 6, 28): SkyPeriod.preDawn,
      at(14, 6, 29): SkyPeriod.sunrise, // sunrise
      at(14, 7, 13): SkyPeriod.sunrise,
      at(14, 7, 14): SkyPeriod.day, // sunrise + 45 min
      at(14, 12, 0): SkyPeriod.day,
      at(14, 14, 46): SkyPeriod.day,
      at(14, 14, 47): SkyPeriod.afternoon, // Asr
      at(14, 16, 35): SkyPeriod.afternoon,
      at(14, 16, 36): SkyPeriod.dusk, // Maghrib - 30 min
      at(14, 18, 35): SkyPeriod.dusk,
      at(14, 18, 36): SkyPeriod.night, // Isha
      at(15, 0, 30): SkyPeriod.night,
      at(15, 5, 5): SkyPeriod.night,
      at(15, 5, 6): SkyPeriod.preDawn, // next Fajr
    };
    cases.forEach((t, p) => expect(skyPeriodAt(t, day), p, reason: '$t'));
  });

  test('a boundary is reached by blending over the 20 minutes before it', () {
    final asr = day.start[PrayerId.asr]!;
    SkyColors c(Duration before) => skyAt(
      asr.subtract(before),
      day,
      brightness: Brightness.light,
      intensity: 1,
      tokens: tokens,
    );
    final dayStop = tokens.light.sky[SkyPeriod.day]!;
    final afternoonStop = tokens.light.sky[SkyPeriod.afternoon]!;
    expect(c(const Duration(minutes: 20)).top, dayStop.top);
    expect(c(Duration.zero).top, afternoonStop.top);
    final mid = c(const Duration(minutes: 10)).top;
    expect(mid, isNot(dayStop.top));
    expect(mid, isNot(afternoonStop.top));
  });

  test('intensity 0 is the neutral theme, untouched by the sky', () {
    for (final b in brightnesses) {
      final p = tokens.palette(b);
      final c = skyAt(
        at(14, 17, 0),
        day,
        brightness: b,
        intensity: 0,
        tokens: tokens,
      );
      expect(c.top, p.background);
      expect(c.bottom, p.background);
      expect(c.surface, p.surface);
    }
  });

  test('adjacent minutes differ by < 10% per channel across boundaries', () {
    List<double> channels(SkyColors c) => [
      for (final x in [c.top, c.bottom, c.surface, c.onSurface]) ...[
        x.r,
        x.g,
        x.b,
      ],
    ];
    for (final b in brightnesses) {
      for (final i in intensities) {
        for (final edge in boundaries()) {
          for (var m = -30; m < 30; m++) {
            final t = edge.add(Duration(minutes: m));
            final x = channels(
              skyAt(t, day, brightness: b, intensity: i, tokens: tokens),
            );
            final y = channels(
              skyAt(
                t.add(const Duration(minutes: 1)),
                day,
                brightness: b,
                intensity: i,
                tokens: tokens,
              ),
            );
            for (var k = 0; k < x.length; k++) {
              expect(
                (x[k] - y[k]).abs(),
                lessThan(0.1),
                reason: '$b i=$i $t channel $k',
              );
            }
          }
        }
      }
    }
  });

  test(
    'text on the surface is >= 4.5:1 every minute, period, theme, intensity',
    () {
      final seen = <(Brightness, double, SkyPeriod)>{};
      for (final b in brightnesses) {
        for (final i in intensities) {
          for (
            var t = day.start[PrayerId.fajr]!;
            t.isBefore(day.nextFajr);
            t = t.add(const Duration(minutes: 1))
          ) {
            final c = skyAt(
              t,
              day,
              brightness: b,
              intensity: i,
              tokens: tokens,
            );
            final why = '$b i=$i $t';
            expect(
              contrast(c.onSurface, c.surface),
              greaterThanOrEqualTo(4.5),
              reason: why,
            );
            expect(
              contrast(c.onSurfaceMuted, c.surface),
              greaterThanOrEqualTo(4.5),
              reason: why,
            );
            // Kind accents are marks, not body text: WCAG non-text 3:1.
            for (final k in MizanKind.values) {
              expect(
                contrast(tokens.palette(b).kinds[k]!, c.surface),
                greaterThanOrEqualTo(3),
                reason: '$why $k',
              );
            }
            seen.add((b, i, skyPeriodAt(t, day)));
          }
        }
      }
      expect(seen, hasLength(2 * 3 * SkyPeriod.values.length));
    },
  );
}
