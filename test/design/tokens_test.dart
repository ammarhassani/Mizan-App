import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/design/sky.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  final t = MizanTokens.defaults();

  test('the defaults are the chosen tokens export, less the dropped knobs', () {
    final file = File('Docs/prototype/chosen-tokens.json');
    final export =
        (jsonDecode(file.readAsStringSync()) as Map)['tokens'] as Map;
    for (final knob in ['density', 'wallTone', 'arabicFont', 'latinFont']) {
      expect(export.remove(knob), isNotNull, reason: knob);
    }
    expect(t.toJson(), export);
  });

  test('tokens survive a JSON round trip with value equality', () {
    final back = MizanTokens.fromJson(
      jsonDecode(jsonEncode(t.toJson())) as Map<String, Object?>,
    );
    expect(back, t);
    expect(back.hashCode, t.hashCode);
    final edited = t.copyWith(skyIntensity: .4, radius: 2);
    expect(edited, isNot(t));
    expect(MizanTokens.fromJson(edited.toJson()), edited);
    expect(edited.skyIntensity, .4);
    expect(edited.light.wall, t.light.wall);
  });

  test('lerp does not interpolate: this below half, the other from it', () {
    final other = t.copyWith(radius: 1);
    expect(t.lerp(other, .49), same(t));
    expect(t.lerp(other, .5), same(other));
    expect(t.lerp(null, .9), same(t));
  });

  test('tuned values are clamped to their ranges on import', () {
    final c = MizanTokens.fromJson({
      ...t.toJson(),
      'radius': 99,
      'motionSpeed': 0.1,
      'skyIntensity': 3,
    });
    expect(c.radius, 4); // hand-cut plaster: 4 px at most
    expect(c.motionSpeed, 0.5);
    expect(c.skyIntensity, 1);
  });

  test('text and edges hold WCAG contrast, both themes', () {
    for (final b in Brightness.values) {
      final p = t.palette(b);
      final why = b.name;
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
      // The keyboard focus ring: WCAG non-text, 3:1 on the wall.
      expect(contrast(p.focus, p.wall), greaterThanOrEqualTo(3), reason: why);
      // A slab's inkSoft edge against a shaded panel: non-text, 3:1.
      expect(
        contrast(p.inkSoft, p.wallShade),
        greaterThanOrEqualTo(3),
        reason: why,
      );
      // Panels and pressed slabs carry ink only.
      expect(
        contrast(p.ink, p.wallShade),
        greaterThanOrEqualTo(4.5),
        reason: why,
      );
    }
  });

  test('every kind has its own mark, and none is a tick', () {
    const kinds = MizanKind.values;
    expect({for (final k in kinds) k.glyph}, hasLength(kinds.length));
    expect(kinds.map((k) => k.glyph), isNot(contains(Glyph.tick)));
  });

  test('the two faces are bundled, with their licences; no icon font', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(t.displayFont, 'Reem Kufi');
    expect(textFont, 'Readex Pro');
    for (final (family, dir) in [
      ('Reem Kufi', 'reem_kufi'),
      ('Readex Pro', 'readex_pro'),
    ]) {
      expect(pubspec, contains('family: $family'));
      expect(File('assets/fonts/$dir/OFL.txt').existsSync(), isTrue);
    }
    final assets = RegExp(r'asset: (assets/fonts/\S+)').allMatches(pubspec);
    expect(assets, isNotEmpty);
    for (final a in assets) {
      expect(File(a[1]!).existsSync(), isTrue, reason: a[1]);
    }
    expect(pubspec, isNot(contains('cupertino_icons')));
    // No Material icon font bundled either (ruling R7).
    expect(pubspec, contains('uses-material-design: false'));
  });

  testWidgets('reduce motion turns every duration to zero', (tester) async {
    Future<Duration> under(bool reduce) async {
      late Duration d;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: Theme(
            data: ThemeData(extensions: [t]),
            child: Builder(
              builder: (context) {
                d = context.tokens.motion(context, context.tokens.standard);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return d;
    }

    expect(await under(true), Duration.zero);
    expect(await under(false), const Duration(milliseconds: 280));
  });

  group('sky', () {
    setUpAll(initEngineTimeZones);

    // The owner's Riyadh day (plan 01's fixture).
    final riyadh = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    late final day = riyadh.prayerDay(const CivilDate(2026, 12, 14));
    tz.TZDateTime at(int d, int h, int m) =>
        tz.TZDateTime(tz.getLocation('Asia/Riyadh'), 2026, 12, d, h, m);

    final intensities = [
      for (final i in [0.0, 0.5, 1.0]) t.copyWith(skyIntensity: i),
    ];

    List<double> channels(SkyColors c) => [
      for (final x in [c.top, c.bottom]) ...[x.r, x.g, x.b],
    ];

    /// Every minute from [from] to [to], both themes, every intensity: no
    /// throw, adjacent minutes under 10% apart per channel, and the prayer
    /// name at 3:1 or more (large text) where it sits.
    void sweep(PrayerDay d, tz.TZDateTime from, tz.TZDateTime to) {
      for (final b in Brightness.values) {
        for (final tk in intensities) {
          SkyColors? last;
          for (
            var m = from;
            !m.isAfter(to);
            m = m.add(const Duration(minutes: 1))
          ) {
            final c = skyAt(m, d, brightness: b, tokens: tk);
            final why = '$b i=${tk.skyIntensity} $m';
            if (last != null) {
              final x = channels(last), y = channels(c);
              for (var k = 0; k < x.length; k++) {
                expect((x[k] - y[k]).abs(), lessThan(.1), reason: '$why ch $k');
              }
            }
            for (final f in nameBand) {
              expect(
                contrast(c.onSky, Color.lerp(c.top, c.bottom, f)!),
                greaterThanOrEqualTo(3),
                reason: '$why at $f',
              );
            }
            last = c;
          }
        }
      }
    }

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
        at(14, 14, 46): SkyPeriod.day,
        at(14, 14, 47): SkyPeriod.afternoon, // Asr
        at(14, 16, 35): SkyPeriod.afternoon,
        at(14, 16, 36): SkyPeriod.dusk, // Maghrib - 30 min
        at(14, 18, 35): SkyPeriod.dusk,
        at(14, 18, 36): SkyPeriod.night, // Isha
        at(15, 5, 5): SkyPeriod.night,
        at(15, 5, 6): SkyPeriod.preDawn, // next Fajr
      };
      cases.forEach((m, p) => expect(skyPeriodAt(m, day), p, reason: '$m'));
    });

    test('a boundary is reached by blending over the 20 minutes before it', () {
      final asr = day.start[PrayerId.asr]!;
      Color top(Duration before) => skyAt(
        asr.subtract(before),
        day,
        brightness: Brightness.light,
        tokens: t,
      ).top;
      final from = t.light.sky[SkyPeriod.day]!.top;
      final to = t.light.sky[SkyPeriod.afternoon]!.top;
      expect(top(const Duration(minutes: 20)), from);
      expect(top(Duration.zero), to);
      expect(top(const Duration(minutes: 10)), isNot(anyOf(from, to)));
    });

    test('intensity 0 is a bare recess in the wall, untouched by the sky', () {
      for (final b in Brightness.values) {
        final c = skyAt(
          at(14, 17, 0),
          day,
          brightness: b,
          tokens: intensities[0],
        );
        expect(c.top, t.palette(b).wallShade);
        expect(c.bottom, t.palette(b).wallShade);
      }
    });

    test('Riyadh: every minute drifts gently and the name reads, in every '
        'period', () {
      sweep(
        day,
        day.start[PrayerId.fajr]!.subtract(const Duration(minutes: 30)),
        day.nextFajr.add(const Duration(minutes: 30)),
      );
      final seen = {
        for (
          var m = day.start[PrayerId.fajr]!;
          m.isBefore(day.nextFajr);
          m = m.add(const Duration(minutes: 1))
        )
          skyPeriodAt(m, day),
      };
      expect(seen, SkyPeriod.values.toSet());
    });

    test('near the pole (69.6°N, 21 June) short periods never jump', () {
      for (final method in [
        CalcMethod.muslimWorldLeague,
        CalcMethod.ummAlQura,
      ]) {
        final d = DayClock(
          const GeoLocation(69.6492, 18.9553, 'Europe/Oslo'), // Tromsø
          PrayerSettings.defaults(method: method),
        ).prayerDay(const CivilDate(2027, 6, 21));
        sweep(
          d,
          d.start[PrayerId.fajr]!.subtract(const Duration(minutes: 30)),
          d.nextFajr.add(const Duration(minutes: 30)),
        );
      }
    });
  });
}
