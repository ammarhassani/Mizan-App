import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/notification_scheduler.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/adhan_sounds.dart';
import 'package:mizan/services/location_service.dart';
import 'package:mizan/ui/axioms/axiom_list.dart';
import 'package:mizan/ui/menu_screen.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan/ui/onboarding/location_picker.dart';
import 'package:mizan/ui/review/muhasabah_screen.dart';
import 'package:mizan/ui/settings/notification_settings.dart';
import 'package:mizan/ui/settings/location_screen.dart';
import 'package:mizan/ui/settings/prayer_settings.dart';
import 'package:mizan/ui/settings/settings_screen.dart';
import 'package:mizan/ui/wall.dart' show BackMark;
import 'package:mizan_engine/mizan_engine.dart';

import '../../fakes.dart';
import '../axioms/axiom_test.dart' show open, press, show, testAxiom;
import '../now/now_screen_test.dart' hide main;
import '../onboarding/onboarding_test.dart' show FakeGeo;
import '../state/state_screen_test.dart' show sunk, words;

const notificationsOff = "Notifications are off in your phone's settings.";

/// Re-plans asked for since the app came up.
var replans = 0;

/// The real scheduler over a fake platform, counting [runNow].
class Replans extends NotificationScheduler {
  Replans(super.service, super.clock);

  @override
  Future<void> runNow() {
    replans++;
    return super.runNow();
  }
}

late FakePlatform alerts;

/// Settings whose location write fails.
class _NoLocationSave extends SettingsRepository {
  _NoLocationSave(super.db);

  @override
  Future<void> saveLocation(GeoLocation l, {String? cityLabel}) async =>
      throw StateError('disk full');
}

/// The app at noon in Riyadh, notifications on a fake platform: [granted]
/// or not, exact alarms [exact] or not.
Future<void> pumpSettings(
  WidgetTester tester, {
  String lang = 'en',
  double scale = 1,
  Size size = const Size(375, 812),
  bool granted = true,
  bool exact = true,
  List<Item>? items,
  List<Override> extra = const [],
}) async {
  replans = 0;
  alerts = FakePlatform()
    ..granted = granted
    ..exactAllowed = exact;
  await pump(
    tester,
    at(12, 0),
    items: items,
    lang: lang,
    scale: scale,
    size: size,
    extra: [
      ...extra,
      notificationPlatformProvider.overrideWithValue(alerts),
      notificationSchedulerProvider.overrideWith(
        (ref) => Replans(
          ref.watch(notificationServiceProvider),
          ref.watch(clockProvider),
        ),
      ),
    ],
  );
}

/// The fixture without its critical intake.
List<Item> quietItems() => [
  for (final i in fixture())
    if (!i.critical) i,
];

SettingsRepository get repo => SettingsRepository(db);
Future<T> read<T>(WidgetTester tester, Future<T> Function() f) async =>
    (await tester.runAsync(f)) as T;
Future<PrayerSettings> savedPrayer(WidgetTester tester) async =>
    (await read<PrayerSettings?>(tester, repo.prayerSettings))!;
Future<NotificationPrefs> savedPrefs(WidgetTester tester) =>
    read(tester, repo.notificationPrefs);

/// [f] pressed: persisted and re-planned.
Future<void> change(WidgetTester tester, Key k) async {
  final before = replans;
  await press(tester, find.byKey(k));
  expect(replans, greaterThan(before), reason: 'no re-plan after $k');
}

void main() {
  setUpAll(loadContentAndFonts);

  group('prayer settings', () {
    testAxiom('every field has a control; each change persists and '
        're-plans', (tester) async {
      await pumpSettings(tester);
      await open(tester, const PrayerSettingsScreen());
      final checks = <(Key, bool Function(PrayerSettings))>[
        (
          methodKey(CalcMethod.egyptian),
          (s) => s.method == CalcMethod.egyptian,
        ),
        (
          highLatKey(HighLatRule.twilightAngle),
          (s) => s.highLat == HighLatRule.twilightAngle,
        ),
        (adjustKey(PrayerId.fajr, 1), (s) => s.adjustments[PrayerId.fajr] == 1),
        (adjustKey(PrayerId.fajr, 1), (s) => s.adjustments[PrayerId.fajr] == 2),
        (
          adjustKey(PrayerId.isha, -1),
          (s) => s.adjustments[PrayerId.isha] == -1,
        ),
        (jumuahKey, (s) => s.jumuahAsDhuhr),
        (combineKey, (s) => !s.travelCombining),
        (
          stayKey(TravelStayRule.noLimit),
          (s) => s.travelStayRule == TravelStayRule.noLimit,
        ),
        (anchorsOnlyKey, (s) => !s.logPrayers),
        (quranExcusedKey, (s) => s.quranInExcused),
        (
          weekStartKey(DateTime.saturday),
          (s) => s.weekStart == DateTime.saturday,
        ),
        (asrKey(AsrMadhab.hanafi), (s) => s.asr == AsrMadhab.hanafi),
      ];
      for (final (k, ok) in checks) {
        await change(tester, k);
        expect(ok(await savedPrayer(tester)), isTrue, reason: '$k');
      }
      // "Use prayers as anchors only" is a switch: on means not logged.
      expect(sunk(tester, anchorsOnlyKey), isTrue);
      expect(find.text('+2 min'), findsOneWidget);
      expect(find.text('-1 min'), findsOneWidget);
    });

    testAxiom('Hanafi Asr: combining turns off, and the note says Asr\'s '
        'chosen end does not apply (D9)', (tester) async {
      await pumpSettings(tester);
      await open(tester, const PrayerSettingsScreen());
      expect((await savedPrayer(tester)).travelCombining, isTrue);
      expect(sunk(tester, combineKey), isTrue);
      await change(tester, asrKey(AsrMadhab.hanafi));
      final s = await savedPrayer(tester);
      expect(s.asr, AsrMadhab.hanafi);
      expect(s.travelCombining, isFalse);
      expect(sunk(tester, combineKey), isFalse);
      final note = find.byKey(hanafiNoteKey);
      expect(note, findsOneWidget);
      final text = textOf(tester, hanafiNoteKey);
      expect(text, contains("Asr's chosen end does not apply"));
      expect(text, contains('Combining prayers while travelling turns off'));
    });

    testAxiom('corrupt stored prayer settings: "Review your prayer settings" '
        'at the top, never MWL in silence', (tester) async {
      await pumpSettings(tester);
      await tester.runAsync(
        () => db
            .into(db.settingsKv)
            .insertOnConflictUpdate(
              SettingsKvCompanion(
                key: const Value('prayerSettings'),
                json: const Value('{"method": 7}'),
              ),
            ),
      );
      await settle(tester);
      await open(tester, const SettingsScreen());
      final review = find.text('Review your prayer settings');
      expect(review, findsOneWidget);
      // Honest about what an edit does: it starts from the defaults.
      expect(
        find.textContaining('starts from the default settings'),
        findsOneWidget,
      );
      for (final other in ['Prayer settings', 'Language', 'Notifications']) {
        expect(
          tester.getTopLeft(review).dy,
          lessThan(tester.getTopLeft(find.text(other)).dy),
          reason: other,
        );
      }
      await press(tester, find.byKey(reviewPrayerKey));
      expect(find.byType(PrayerSettingsScreen), findsOneWidget);
      // What is in use, shown as it is: the fallback, MWL.
      expect(sunk(tester, methodKey(CalcMethod.muslimWorldLeague)), isTrue);
      await change(tester, methodKey(CalcMethod.ummAlQura));
      expect((await savedPrayer(tester)).method, CalcMethod.ummAlQura);
      await press(tester, find.byType(BackMark).last);
      expect(find.byType(PrayerSettingsScreen), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('Review your prayer settings'), findsNothing);
    });
  });

  group('notifications', () {
    testAxiom('adhan, first need: enabling asks once; denied, the switch '
        'stays on with one quiet line, and nothing asks again', (tester) async {
      await pumpSettings(tester, granted: false);
      await open(tester, const NotificationSettingsScreen());
      // Never asked yet: nothing to say about it.
      expect(find.text(notificationsOff), findsNothing);
      await change(tester, adhanKey(PrayerId.fajr));
      expect(alerts.permissionRequests, 1);
      expect(await read(tester, repo.notificationsAsked), isTrue);
      expect((await savedPrefs(tester)).adhan[PrayerId.fajr], isTrue);
      expect(sunk(tester, adhanKey(PrayerId.fajr)), isTrue);
      expect(find.text(notificationsOff), findsOneWidget);
      expect(badCopy(notificationsOff), isFalse);

      await change(tester, adhanKey(PrayerId.maghrib));
      expect(alerts.permissionRequests, 1, reason: 'no nagging');
      expect((await savedPrefs(tester)).adhan[PrayerId.maghrib], isTrue);
      expect(find.text(notificationsOff), findsOneWidget);

      await change(tester, adhanKey(PrayerId.fajr));
      expect((await savedPrefs(tester)).adhan[PrayerId.fajr], isFalse);
    });

    testAxiom('granted: enabling adhan goes through ensurePermission, no '
        'prompt, no line', (tester) async {
      await pumpSettings(tester);
      await open(tester, const NotificationSettingsScreen());
      await change(tester, adhanKey(PrayerId.isha));
      expect(await read(tester, repo.notificationsAsked), isTrue);
      expect(alerts.permissionRequests, 0);
      expect(find.text(notificationsOff), findsNothing);
    });

    testAxiom('exact alarms not allowed (Android): one notice, its Allow '
        'exact alarms opens the system setting', (tester) async {
      await pumpSettings(tester, exact: false);
      await open(tester, const NotificationSettingsScreen());
      // A critical intake (the fixture's) is a first need on its own.
      expect(find.byKey(exactAlarmsKey), findsOneWidget);
      expect(alerts.exactRequests, 0, reason: 'never opened unasked');
      await change(tester, adhanKey(PrayerId.fajr));
      await change(tester, adhanKey(PrayerId.dhuhr));
      expect(find.byKey(exactAlarmsKey), findsOneWidget);
      expect(find.text('Allow exact alarms'), findsOneWidget);
      await press(tester, find.byKey(exactAlarmsKey));
      expect(alerts.exactRequests, 1);
    });

    testAxiom('exact alarms not allowed, no critical intake: the notice '
        'comes with the first adhan', (tester) async {
      await pumpSettings(tester, exact: false, items: quietItems());
      await open(tester, const NotificationSettingsScreen());
      expect(find.byKey(exactAlarmsKey), findsNothing);
      await change(tester, adhanKey(PrayerId.fajr));
      expect(find.byKey(exactAlarmsKey), findsOneWidget);
      expect(alerts.exactRequests, 0, reason: 'never opened unasked');
    });

    testAxiom('exact alarms allowed: no notice', (tester) async {
      await pumpSettings(tester);
      await open(tester, const NotificationSettingsScreen());
      await change(tester, adhanKey(PrayerId.fajr));
      expect(find.byKey(exactAlarmsKey), findsNothing);
    });

    testAxiom('digests: after which prayers, at most three; the commitment '
        'reminder', (tester) async {
      await pumpSettings(tester);
      await open(tester, const NotificationSettingsScreen());
      List<PrayerId> after() => [
        for (final p in PrayerId.values)
          if (sunk(tester, digestKey(p))) p,
      ];
      expect(after(), [PrayerId.fajr, PrayerId.dhuhr, PrayerId.maghrib]);
      expect(find.byKey(digestsFullKey), findsNothing);
      // A fourth: nothing written, one quiet line.
      final before = replans;
      await press(tester, find.byKey(digestKey(PrayerId.isha)));
      expect(replans, before, reason: 'a refused fourth writes nothing');
      expect(after(), [PrayerId.fajr, PrayerId.dhuhr, PrayerId.maghrib]);
      expect((await savedPrefs(tester)).digestAfter, hasLength(3));
      expect(find.byKey(digestsFullKey), findsOneWidget);
      expect(textOf(tester, digestsFullKey), contains('Up to three'));
      expect(badCopy(textOf(tester, digestsFullKey)), isFalse);
      await change(tester, digestKey(PrayerId.dhuhr));
      expect((await savedPrefs(tester)).digestAfter, [
        PrayerId.fajr,
        PrayerId.maghrib,
      ]);
      await change(tester, digestKey(PrayerId.isha));
      expect((await savedPrefs(tester)).digestAfter, [
        PrayerId.fajr,
        PrayerId.maghrib,
        PrayerId.isha,
      ]);
      expect(after(), [PrayerId.fajr, PrayerId.maghrib, PrayerId.isha]);

      expect((await savedPrefs(tester)).axiomStartReminder, isFalse);
      await change(tester, axiomReminderKey);
      expect((await savedPrefs(tester)).axiomStartReminder, isTrue);
    });

    testAxiom('the row needs a cleared sound: none shipped, no row', (
      tester,
    ) async {
      await pumpSettings(tester);
      await open(tester, const NotificationSettingsScreen());
      await change(tester, adhanKey(PrayerId.fajr));
      expect(find.text('Adhan sound'), findsNothing);
    });

    testAxiom('a cleared sound: Default plus the list once an adhan is on; '
        'choosing one saves adhanSound', (tester) async {
      await pumpSettings(
        tester,
        extra: [
          adhanSoundsProvider.overrideWithValue(const [
            AdhanSound(
              id: 'makkah',
              androidRaw: 'makkah',
              iosFile: 'makkah.caf',
            ),
          ]),
        ],
      );
      await open(tester, const NotificationSettingsScreen());
      expect(find.text('Adhan sound'), findsNothing, reason: 'no adhan on');
      await change(tester, adhanKey(PrayerId.fajr));
      expect(find.text('Adhan sound'), findsOneWidget);
      expect(find.text('Default'), findsOneWidget);
      expect(sunk(tester, adhanSoundKey('default')), isTrue);
      await change(tester, adhanSoundKey('makkah'));
      expect((await savedPrefs(tester)).adhanSound, 'makkah');
      expect(sunk(tester, adhanSoundKey('makkah')), isTrue);
    });

    testAxiom('a saved sound that is no longer cleared shows Default sunk', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        extra: [
          adhanSoundsProvider.overrideWithValue(const [
            AdhanSound(
              id: 'makkah',
              androidRaw: 'makkah',
              iosFile: 'makkah.caf',
            ),
          ]),
        ],
      );
      await tester.runAsync(
        () => repo.saveNotificationPrefs(
          NotificationPrefs(adhan: {PrayerId.fajr: true}, adhanSound: 'ghost'),
        ),
      );
      await open(tester, const NotificationSettingsScreen());
      expect(sunk(tester, adhanSoundKey('default')), isTrue);
      expect(sunk(tester, adhanSoundKey('makkah')), isFalse);
      expect((await savedPrefs(tester)).adhanSound, 'ghost');
    });

    testAxiom('a tapped muhasabah notification opens the muhasabah screen', (
      tester,
    ) async {
      await pumpSettings(tester);
      final c = ProviderScope.containerOf(
        tester.element(find.byType(NowScreen)),
      );
      c.read(notificationOpensProvider).value = 'muhasabah';
      await settle(tester);
      expect(find.byType(MuhasabahScreen), findsOneWidget);
      expect(c.read(notificationOpensProvider).value, isNull);
    });
  });

  group('general', () {
    testAxiom('theme, haptics, Calm mode, wellbeing check, muhasabah '
        'reminder and the Hijri date each persist', (tester) async {
      await pumpSettings(tester);
      await open(tester, const SettingsScreen());
      expect(sunk(tester, themeKey('system')), isTrue);
      await press(tester, find.byKey(themeKey('dark')));
      expect(await read(tester, repo.themeMode), 'dark');
      expect(sunk(tester, themeKey('dark')), isTrue);

      expect(sunk(tester, hapticsKey), isTrue);
      await press(tester, find.byKey(hapticsKey));
      expect(await read(tester, repo.haptics), isFalse);
      expect(sunk(tester, hapticsKey), isFalse);

      await change(tester, calmKey);
      expect((await savedPrefs(tester)).calmMode, isTrue);
      expect(sunk(tester, calmKey), isTrue);

      expect(sunk(tester, wellbeingKey), isTrue);
      await press(tester, find.byKey(wellbeingKey));
      expect(await read(tester, repo.wellbeingCheck), isFalse);

      await change(tester, muhasabahKey);
      expect((await savedPrefs(tester)).muhasabahReminder, isTrue);

      expect(sunk(tester, hijriKey(0)), isTrue);
      await change(tester, hijriKey(1));
      expect((await savedPrayer(tester)).hijriOffsetDays, 1);
      expect(sunk(tester, hijriKey(1)), isTrue);
    });

    // Review Focus 1.
    testAxiom('flipping the language deep in Settings flips every string '
        'and the direction; then Arabic digits flip every number', (
      tester,
    ) async {
      await pumpSettings(tester);
      await press(tester, find.byKey(menuKey));
      await press(tester, find.text('Settings'));
      expect(find.byType(SettingsScreen), findsOneWidget);
      BuildContext here() => tester.element(find.byType(SettingsScreen));
      expect(Directionality.of(here()), TextDirection.ltr);
      final arabicLetter = RegExp('[ء-ي]');
      expect([
        for (final w in words(tester))
          if (arabicLetter.hasMatch(w) && w != 'العربية') w,
      ], isEmpty);

      await change(tester, languageKey('ar'));
      expect(await read(tester, repo.languageCode), 'ar');
      expect(Directionality.of(here()), TextDirection.rtl);
      final latin = RegExp('[A-Za-z]');
      expect([
        for (final w in words(tester))
          if (latin.hasMatch(w) && w != 'English') w,
      ], isEmpty);
      expect(sunk(tester, languageKey('ar')), isTrue);

      await change(tester, digitsKey(true));
      expect(await read(tester, repo.arabicDigits), isTrue);
      final all = words(tester);
      expect([
        for (final w in all)
          if (RegExp('[0-9]').hasMatch(w)) w,
      ], isEmpty);
      expect(all.where((w) => RegExp('[٠-٩]').hasMatch(w)), isNotEmpty);
      // The whole app went with it.
      await press(tester, find.byType(BackMark).last);
      expect(find.byType(SettingsScreen), findsNothing);
      expect(find.text('الإعدادات'), findsOneWidget); // the menu's row
    });
  });

  group('entry points', () {
    testAxiom('My commitments lives under Settings, not on the menu', (
      tester,
    ) async {
      await pumpSettings(tester);
      await press(tester, find.byKey(menuKey));
      expect(find.byType(MenuScreen), findsOneWidget);
      expect(find.text('My commitments'), findsNothing);
      await press(tester, find.text('Settings'));
      await press(tester, find.byKey(commitmentsRowKey));
      expect(find.byType(AxiomList), findsOneWidget);
    });

    testAxiom('Location: the onboarding place picker; a city saved moves '
        'the prayer times and re-plans the notifications', (tester) async {
      final places = LocationService(
        FakeGeo(GeoPermission.granted),
        () async => riyadh.tzName,
        rootBundle,
      );
      await tester.runAsync(() => places.search('warm')); // read once
      await pumpSettings(
        tester,
        extra: [locationServiceProvider.overrideWithValue(places)],
      );
      await open(tester, const SettingsScreen());
      await press(tester, find.byKey(locationRowKey));
      expect(find.byType(LocationPicker), findsOneWidget);
      // Save with nothing chosen: asked for a place, nothing written.
      await press(tester, find.byKey(locationSaveKey));
      expect(find.text('Choose a city or use your location.'), findsOneWidget);
      await show(tester, find.byKey(citySearchKey));
      await tester.enterText(
        find.descendant(
          of: find.byKey(citySearchKey),
          matching: find.byType(EditableText),
        ),
        'Jeddah',
      );
      await settle(tester);
      await press(tester, find.text('Jeddah, SA').first);
      final before = replans;
      await press(tester, find.byKey(locationSaveKey));
      expect(find.byType(LocationPicker), findsNothing);
      final s = SettingsRepository(db);
      final loc = (await tester.runAsync(s.location))!;
      expect(loc.lat, closeTo(21.5, .2));
      expect(await tester.runAsync(s.cityLabel), 'Jeddah');
      expect(replans, greaterThan(before));

      // The phone's location again: it follows the phone, no city label.
      await press(tester, find.byKey(locationRowKey));
      await press(tester, find.byKey(useLocationKey));
      await press(tester, find.byKey(locationSaveKey));
      expect(await tester.runAsync(s.cityLabel), isNull);
      expect((await tester.runAsync(s.location))!.lat, riyadh.lat);
    });

    group('Location', () {
      Future<void> openLocation(
        WidgetTester tester, {
        List<Override> extra = const [],
      }) async {
        final places = LocationService(
          FakeGeo(GeoPermission.granted),
          () async => riyadh.tzName,
          rootBundle,
        );
        await tester.runAsync(() => places.search('warm')); // read once
        await pumpSettings(
          tester,
          extra: [locationServiceProvider.overrideWithValue(places), ...extra],
        );
        await open(tester, const SettingsScreen());
        await press(tester, find.byKey(locationRowKey));
      }

      Future<void> pick(WidgetTester tester, String query, String label) async {
        await show(tester, find.byKey(citySearchKey));
        await tester.enterText(
          find.descendant(
            of: find.byKey(citySearchKey),
            matching: find.byType(EditableText),
          ),
          query,
        );
        await settle(tester);
        await press(tester, find.text(label).first);
      }

      testAxiom('the saved place shows at the top', (tester) async {
        await openLocation(tester);
        expect(
          find.text("Saved place: This phone's location"),
          findsOneWidget,
        );
        await pick(tester, 'Jeddah', 'Jeddah, SA');
        await press(tester, find.byKey(locationSaveKey));
        await press(tester, find.byKey(locationRowKey));
        expect(find.text('Saved place: Jeddah'), findsOneWidget);
      });

      const offer =
          'Use Egyptian General Authority of Survey, suggested for this place';

      testAxiom('a failed save keeps the screen open with one plain line, '
          'and changes neither the place nor the method', (tester) async {
        await openLocation(
          tester,
          extra: [
            settingsRepositoryProvider.overrideWith(
              (ref) => _NoLocationSave(ref.watch(databaseProvider)),
            ),
          ],
        );
        await pick(tester, 'Cairo', 'Cairo, EG');
        await press(tester, find.byKey(suggestMethodKey));
        await press(tester, find.byKey(locationSaveKey));
        expect(find.byType(LocationScreen), findsOneWidget);
        expect(find.text("This can't be saved yet"), findsOneWidget);
        expect((await tester.runAsync(repo.location))!.tzName, riyadh.tzName);
        expect((await savedPrayer(tester)).method, CalcMethod.ummAlQura);
      });

      testAxiom('a place whose suggested method differs: one quiet line '
          'offers it; chosen, it is saved with the place, in one write and '
          'one re-plan; never by itself', (tester) async {
        await openLocation(tester);
        // Jeddah suggests Umm al-Qura, the method in use: nothing offered.
        await pick(tester, 'Jeddah', 'Jeddah, SA');
        expect(find.textContaining('suggested for this place'), findsNothing);
        await pick(tester, 'Cairo', 'Cairo, EG');
        expect(find.text(offer), findsOneWidget);
        expect(sunk(tester, suggestMethodKey), isFalse);
        final before = replans;
        await press(tester, find.byKey(suggestMethodKey));
        // Chosen, not saved: the place in use keeps its method.
        expect(sunk(tester, suggestMethodKey), isTrue);
        expect((await savedPrayer(tester)).method, CalcMethod.ummAlQura);
        expect(replans, before);
        await press(tester, find.byKey(locationSaveKey));
        expect(find.byType(LocationScreen), findsNothing);
        expect((await savedPrayer(tester)).method, CalcMethod.egyptian);
        expect((await tester.runAsync(repo.location))!.tzName, 'Africa/Cairo');
        expect(replans, before + 1);
      });

      testAxiom('Back without Save changes nothing', (tester) async {
        await openLocation(tester);
        await pick(tester, 'Cairo', 'Cairo, EG');
        await press(tester, find.byKey(suggestMethodKey));
        await press(tester, find.byType(BackMark).last);
        expect(find.byType(LocationScreen), findsNothing);
        expect((await savedPrayer(tester)).method, CalcMethod.ummAlQura);
        expect((await tester.runAsync(repo.location))!.tzName, riyadh.tzName);
      });
    });

    testAxiom('Settings opens prayer settings and notifications', (
      tester,
    ) async {
      await pumpSettings(tester);
      await open(tester, const SettingsScreen());
      await press(tester, find.byKey(prayerRowKey));
      expect(find.byType(PrayerSettingsScreen), findsOneWidget);
      await press(tester, find.byType(BackMark).last);
      await press(tester, find.byKey(notificationsRowKey));
      expect(find.byType(NotificationSettingsScreen), findsOneWidget);
    });
  });

  // Review Focus 5: Arabic, 2x text, a 360x640 phone.
  group('2x Arabic at 360x640', () {
    for (final (name, screen, primary, others) in [
      (
        'settings',
        const SettingsScreen() as Widget,
        prayerRowKey as Key,
        [commitmentsRowKey as Key, wellbeingKey],
      ),
      (
        'prayer settings',
        const PrayerSettingsScreen(),
        methodKey(CalcMethod.egyptian),
        [adjustKey(PrayerId.isha, 1), weekStartKey(DateTime.monday)],
      ),
      (
        'notifications',
        const NotificationSettingsScreen(),
        adhanKey(PrayerId.fajr),
        [digestKey(PrayerId.isha), axiomReminderKey],
      ),
    ]) {
      testAxiom('$name: the primary control, and the last, are reachable', (
        tester,
      ) async {
        await pumpSettings(
          tester,
          lang: 'ar',
          scale: 2,
          size: const Size(360, 640),
        );
        await open(tester, screen);
        // Scrolled into view and hit-testable, down to the last control.
        for (final k in others) {
          await show(tester, find.byKey(k));
          expect(find.byKey(k).hitTestable(), findsOneWidget, reason: '$k');
        }
        await press(tester, find.byKey(primary));
      });
    }
  });
}
