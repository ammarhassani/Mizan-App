import 'dart:convert';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

void main() {
  test('prefs keep the sound', () {
    final p = NotificationPrefs(adhanSound: 'makkah');
    final back = NotificationPrefs.fromJson(
      jsonDecode(jsonEncode(p.toJson())) as Map<String, Object?>,
    );
    expect(back.adhanSound, 'makkah');
    expect(back, p);
    expect(p.copyWith(adhanSound: 'default').adhanSound, 'default');
    // Old JSON, written before the setting existed.
    final old = Map<String, Object?>.of(p.toJson())..remove('adhanSound');
    expect(NotificationPrefs.fromJson(old).adhanSound, 'default');
    expect(NotificationPrefs.defaults().adhanSound, 'default');
  });
}
