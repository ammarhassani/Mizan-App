import 'dart:convert';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

void main() {
  test('JSON round trip and equality', () {
    final s = PrayerSettings.defaults(
      method: CalcMethod.dubai,
    ).copyWith(adjustments: {PrayerId.fajr: 2}, hijriOffsetDays: -1);
    final back = PrayerSettings.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>,
    );
    expect(back, s);
    expect(back.hashCode, s.hashCode);
    expect(back.breakMinutes[PrayerId.isha], 20);
    final custom = s.copyWith(
      asr: AsrMadhab.hanafi,
      highLat: HighLatRule.seventhOfTheNight,
      breakMinutes: {PrayerId.dhuhr: 30},
      jumuahAsDhuhr: true,
      logPrayers: false,
      quranInExcused: true,
      weekStart: DateTime.saturday,
      travelStayRule: TravelStayRule.noLimit,
    );
    final back2 = PrayerSettings.fromJson(
      jsonDecode(jsonEncode(custom.toJson())) as Map<String, Object?>,
    );
    expect(back2, custom);
    expect(back2.hashCode, custom.hashCode);
  });

  test('settings saved before travelStayRule load with Ibn Baz\'s rule', () {
    final s = PrayerSettings.defaults(method: CalcMethod.ummAlQura);
    expect(s.travelStayRule, TravelStayRule.ibnBaz4Days);
    final old = jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>
      ..remove('travelStayRule');
    expect(PrayerSettings.fromJson(old), s);
  });

  test('travelCombining turns off only on a change to Hanafi (R91)', () {
    final s = PrayerSettings.defaults(method: CalcMethod.karachi);
    expect(s.travelCombining, isTrue);
    final hanafi = s.copyWith(asr: AsrMadhab.hanafi);
    expect(hanafi.travelCombining, isFalse);
    // A Hanafi who opts back in keeps it when Hanafi is passed again.
    final optedIn = hanafi.copyWith(travelCombining: true);
    expect(optedIn.copyWith(asr: AsrMadhab.hanafi).travelCombining, isTrue);
    expect(optedIn.copyWith(asr: AsrMadhab.shafii).travelCombining, isTrue);
    expect(
      s.copyWith(asr: AsrMadhab.hanafi, travelCombining: true).travelCombining,
      isTrue,
    );
  });
}
