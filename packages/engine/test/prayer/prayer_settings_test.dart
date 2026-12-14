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
  });
}
