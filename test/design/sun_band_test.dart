import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/design/clay/sun_band.dart';
import 'package:mizan/design/look.dart';
import 'package:mizan/design/sky.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan_engine/mizan_engine.dart';

void main() {
  late PrayerDay day;
  setUpAll(() {
    initEngineTimeZones();
    day = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    ).prayerDay(const CivilDate(2026, 12, 14));
  });

  /// The band, 360 wide, in [dir]; returns the prayers its taps chose.
  Future<List<PrayerId>> band(
    WidgetTester tester,
    Map<PrayerId, String> names, {
    TextDirection dir = TextDirection.ltr,
  }) async {
    final t = MizanTokens.defaults(), p = t.light;
    final chosen = <PrayerId>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: dir,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: 360,
            child: SunBand(
              look: Look(
                t,
                SkyColors(p.wallShade, p.wallShade, p.ink),
                Brightness.light,
              ),
              day: day,
              names: names,
              quiet: [day.midnight],
              now: day.start[PrayerId.asr],
              onTick: chosen.add,
            ),
          ),
        ),
      ),
    );
    return chosen;
  }

  testWidgets('a name under each named prayer, none for a bare tick; a '
      'tapped name tells which', (tester) async {
    final chosen = await band(tester, {
      PrayerId.fajr: 'Fajr',
      PrayerId.isha: 'Isha',
    });
    expect(find.byKey(tickKey(PrayerId.fajr)), findsOneWidget);
    expect(find.byKey(tickKey(PrayerId.isha)), findsOneWidget);
    expect(find.byKey(tickKey(PrayerId.dhuhr)), findsNothing);
    expect(find.text('Isha'), findsOneWidget);
    await tester.tap(find.byKey(tickKey(PrayerId.isha)));
    // The band near the start picks the nearest named tick: Fajr.
    final r = tester.getRect(find.byType(SunBand));
    await tester.tapAt(r.topLeft + const Offset(2, 20));
    expect(chosen, [PrayerId.isha, PrayerId.fajr]);
  });

  testWidgets("each name sits on the wall's plaster, so a leader passing "
      'under it never crosses its letters (M4)', (tester) async {
    await band(tester, {for (final p in PrayerId.values) p: p.name});
    final wall = MizanTokens.defaults().light.wall;
    for (final p in PrayerId.values) {
      final boxes = tester.widgetList<ColoredBox>(
        find.descendant(
          of: find.byKey(tickKey(p)),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(boxes.map((b) => b.color), contains(wall), reason: p.name);
    }
  });

  testWidgets('right to left, the day starts at the right', (tester) async {
    final chosen = await band(tester, {
      PrayerId.fajr: 'الفجر',
      PrayerId.isha: 'العشاء',
    }, dir: TextDirection.rtl);
    expect(
      tester.getCenter(find.byKey(tickKey(PrayerId.fajr))).dx,
      greaterThan(tester.getCenter(find.byKey(tickKey(PrayerId.isha))).dx),
    );
    final r = tester.getRect(find.byType(SunBand));
    await tester.tapAt(r.topRight + const Offset(-2, 20));
    expect(chosen, [PrayerId.fajr]);
  });

  testWidgets('with no names (an excused day) nothing is tappable', (
    tester,
  ) async {
    final chosen = await band(tester, const {});
    for (final p in PrayerId.values) {
      expect(find.byKey(tickKey(p)), findsNothing);
    }
    await tester.tapAt(tester.getCenter(find.byType(SunBand)));
    expect(chosen, isEmpty);
    expect(find.byType(Text), findsNothing);
  });
}
