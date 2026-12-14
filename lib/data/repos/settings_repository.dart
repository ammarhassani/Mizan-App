import 'dart:convert';

import 'package:mizan_engine/mizan_engine.dart';

import '../db/database.dart';

class SettingsRepository {
  final MizanDatabase _db;
  SettingsRepository(this._db);

  Future<Object?> _get(String key) async {
    final row = await (_db.select(
      _db.settingsKv,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row == null ? null : jsonDecode(row.json);
  }

  Future<void> _put(String key, Object? value) => _db
      .into(_db.settingsKv)
      .insertOnConflictUpdate(
        SettingsKvCompanion.insert(key: key, json: jsonEncode(value)),
      );

  Map<String, Object?> _map(Object o) => (o as Map).cast<String, Object?>();

  Future<PrayerSettings?> prayerSettings() async {
    final v = await _get('prayerSettings');
    return v == null ? null : PrayerSettings.fromJson(_map(v));
  }

  Future<void> savePrayerSettings(PrayerSettings s) =>
      _put('prayerSettings', s.toJson());

  Future<GeoLocation?> location() async {
    final v = await _get('location');
    return v == null ? null : GeoLocation.fromJson(_map(_map(v)['geo']!));
  }

  Future<void> saveLocation(GeoLocation l, {String? cityLabel}) =>
      _put('location', {'geo': l.toJson(), 'cityLabel': cityLabel});

  Future<NotificationPrefs> notificationPrefs() async {
    final v = await _get('notificationPrefs');
    return v == null
        ? NotificationPrefs.defaults()
        : NotificationPrefs.fromJson(_map(v));
  }

  Future<void> saveNotificationPrefs(NotificationPrefs p) =>
      _put('notificationPrefs', p.toJson());

  Future<String?> languageCode() async => await _get('languageCode') as String?;
  Future<void> saveLanguageCode(String code) => _put('languageCode', code);

  Future<bool> arabicDigits() async =>
      await _get('arabicDigits') as bool? ?? false;
  Future<void> saveArabicDigits(bool v) => _put('arabicDigits', v);

  Future<bool> onboardingDone() async =>
      await _get('onboardingDone') as bool? ?? false;
  Future<void> setOnboardingDone() => _put('onboardingDone', true);
}
