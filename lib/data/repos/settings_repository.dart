import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm, TableUpdateQuery;
import 'package:mizan_engine/mizan_engine.dart';

import '../db/database.dart';

/// Settings are recoverable: a corrupt value reads as if the key were absent.
class SettingsRepository {
  final MizanDatabase _db;
  SettingsRepository(this._db);

  Future<T> _read<T>(
    String key,
    T fallback,
    T Function(Object json) decode, {
    T? corrupt,
  }) async {
    final row = await (_db.select(
      _db.settingsKv,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return fallback;
    try {
      return decode(jsonDecode(row.json) as Object);
    } catch (_) {
      return corrupt ?? fallback;
    }
  }

  Future<void> _put(String key, Object? value) => _db
      .into(_db.settingsKv)
      .insertOnConflictUpdate(
        SettingsKvCompanion.insert(key: key, json: jsonEncode(value)),
      );

  Map<String, Object?> _map(Object? o) => (o as Map).cast<String, Object?>();

  /// [f]'s writes as one: all of them land, or none.
  Future<T> transaction<T>(Future<T> Function() f) => _db.transaction(f);

  /// Emits after any setting is written.
  Stream<void> watch() =>
      _db.tableUpdates(TableUpdateQuery.onTableName('settings_kv'));

  Future<PrayerSettings?> prayerSettings() => _read<PrayerSettings?>(
    'prayerSettings',
    null,
    (j) => PrayerSettings.fromJson(_map(j)),
  );

  Future<void> savePrayerSettings(PrayerSettings s) =>
      _put('prayerSettings', s.toJson());

  /// Prayer settings are saved but cannot be read: Settings asks for a
  /// review instead of using the fallback in silence.
  Future<bool> prayerSettingsCorrupt() => _read('prayerSettings', false, (j) {
    PrayerSettings.fromJson(_map(j));
    return false;
  }, corrupt: true);

  Future<GeoLocation?> location() => _read<GeoLocation?>(
    'location',
    null,
    (j) => GeoLocation.fromJson(_map(_map(j)['geo'])),
  );

  /// Null when the location follows the device.
  Future<String?> cityLabel() =>
      _read<String?>('location', null, (j) => _map(j)['cityLabel'] as String?);

  Future<void> saveLocation(GeoLocation l, {String? cityLabel}) =>
      _put('location', {'geo': l.toJson(), 'cityLabel': cityLabel});

  Future<NotificationPrefs> notificationPrefs() => _read(
    'notificationPrefs',
    NotificationPrefs.defaults(),
    (j) => NotificationPrefs.fromJson(_map(j)),
  );

  Future<void> saveNotificationPrefs(NotificationPrefs p) =>
      _put('notificationPrefs', p.toJson());

  Future<String?> languageCode() =>
      _read<String?>('languageCode', null, (j) => j as String);
  Future<void> saveLanguageCode(String code) => _put('languageCode', code);

  Future<bool> arabicDigits() => _read('arabicDigits', false, (j) => j as bool);
  Future<void> saveArabicDigits(bool v) => _put('arabicDigits', v);

  /// Notifications were asked for once (their first need came): never
  /// again from the app.
  Future<bool> notificationsAsked() =>
      _read('notificationsAsked', false, (j) => j as bool);
  Future<void> setNotificationsAsked() => _put('notificationsAsked', true);

  Future<bool> onboardingDone() =>
      _read('onboardingDone', false, (j) => j as bool);
  Future<void> setOnboardingDone({CivilDate? today}) async {
    await _put('onboardingDone', true);
    if (today != null && await _storedFirstDay() == null) {
      await _put('firstDay', today.toIso());
    }
  }

  Future<CivilDate?> _storedFirstDay() =>
      _read<CivilDate?>('firstDay', null, (j) => CivilDate.parse(j as String));

  /// The first day of use, for the 90-day novelty window (spec §6.16): the
  /// stored onboarding day, else the earliest event's Mizan day, else
  /// [today]. Stored once found, so it never moves.
  Future<CivilDate> firstDay(CivilDate today) async {
    final stored = await _storedFirstDay();
    if (stored != null) return stored;
    final first =
        await (_db.select(_db.events)
              ..orderBy([(t) => OrderingTerm.asc(t.mizanDay)])
              ..limit(1))
            .getSingleOrNull();
    final day = first == null ? today : CivilDate.parse(first.mizanDay);
    await _put('firstDay', day.toIso());
    return day;
  }

  static const themeModes = {'system', 'light', 'dark'};

  /// One of [themeModes]; anything else reads as `system`.
  Future<String> themeMode() => _read(
    'themeMode',
    'system',
    (j) => themeModes.contains(j) ? j as String : throw FormatException('$j'),
  );
  Future<void> saveThemeMode(String mode) => themeModes.contains(mode)
      ? _put('themeMode', mode)
      : throw ArgumentError.value(mode, 'mode');

  /// The prayers the user already keeps (onboarding): the only "After
  /// [prayer]" anchors suggested for a habit (spec §6.7). Default: all five.
  Future<Set<PrayerId>> keptPrayers() => _read(
    'keptPrayers',
    PrayerId.values.toSet(),
    (j) => {for (final n in j as List) PrayerId.values.byName(n as String)},
  );
  Future<void> saveKeptPrayers(Set<PrayerId> p) => _put('keptPrayers', [
    for (final x in PrayerId.values)
      if (p.contains(x)) x.name,
  ]);

  Future<bool> haptics() => _read('haptics', true, (j) => j as bool);
  Future<void> saveHaptics(bool v) => _put('haptics', v);

  Future<bool> wellbeingCheck() =>
      _read('wellbeingCheck', true, (j) => j as bool);
  Future<void> saveWellbeingCheck(bool v) => _put('wellbeingCheck', v);

  /// The day each habit's step-up offer was last declined, by item id: the
  /// offer stays away for 14 days after (spec §6.8).
  Future<Map<String, CivilDate>> stepUpDeclines() => _read(
    'stepUpDeclines',
    const {},
    (j) => {
      for (final e in (j as Map).entries)
        e.key as String: CivilDate.parse(e.value as String),
    },
  );
  Future<void> declineStepUp(String itemId, CivilDate day) async =>
      _put('stepUpDeclines', {
        for (final e in (await stepUpDeclines()).entries)
          e.key: e.value.toIso(),
        itemId: day.toIso(),
      });
}
