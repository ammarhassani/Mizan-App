import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/now_controller.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/widget_service.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const from = CivilDate(2026, 12, 1);
  late DayClock dayClock;
  late FakeClock clock;
  late MizanDatabase db;
  late SettingsRepository settings;
  late FakePlatform notifications;
  late FakeWidgetPlatform widgets;
  setUpAll(initEngineTimeZones);
  setUp(() async {
    dayClock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    clock = FakeClock(tz.TZDateTime(dayClock.loc.zone, 2026, 12, 14, 12));
    db = MizanDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    settings = SettingsRepository(db);
    notifications = FakePlatform();
    widgets = FakeWidgetPlatform();
  });

  /// The app's services, started ([located] unless a test says not);
  /// [settle]d before a test changes anything.
  Future<ProviderContainer> start({bool located = true}) async {
    if (located) {
      await settings.saveLocation(dayClock.loc, cityLabel: 'Riyadh');
      await settings.savePrayerSettings(dayClock.settings);
    }
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        notificationPlatformProvider.overrideWithValue(notifications),
        widgetPlatformProvider.overrideWithValue(widgets),
        contentProvider.overrideWithValue(
          const AsyncData(ContentBundle(seasons: SeasonPack([]), paths: {})),
        ),
      ],
    );
    addTearDown(c.dispose);
    c.listen(notificationSchedulerProvider, (_, _) {});
    return c;
  }

  /// The start's runs are over (the first, and the one its data's arrival
  /// scheduled): nothing saved yet counts.
  Future<void> settle() async {
    await eventually(() => widgets.saved.length >= 2 ? true : null);
    widgets.saved.clear();
    widgets.refreshes = 0;
  }

  /// Waits for the next publish and returns it, within the debounce.
  Future<Map<String, Object?>> published() async {
    final watch = Stopwatch()..start();
    await eventually(() => widgets.saved.isNotEmpty ? true : null);
    expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
    expect(widgets.saved, hasLength(1));
    expect(widgets.refreshes, 1);
    final s = widgets.last;
    widgets.saved.clear();
    widgets.refreshes = 0;
    return s;
  }

  List<String> titles(Map<String, Object?> s) => [
    for (final k in ['next', 'today'])
      for (final e in s[k] as List) (e as Map)['title'] as String,
  ];

  test('every replan publishes', () async {
    await start();
    await settle();
    await ItemRepository(db).create(
      const Item(
        id: 'quran',
        kind: ItemKind.habit,
        name: 'Quran',
        timings: [AnytimeTiming(AnytimePeriod.day)],
        repeat: DailyRepeat(),
        startDate: from,
        habitClass: HabitClass.worshipVoluntary,
      ),
      from,
    );
    expect(titles(await published()), contains('Quran'));
  });

  test('settings change republishes', () async {
    await start();
    await settle();
    expect(notifications.initCalls, 1);

    await settings.saveLanguageCode('ar');
    final ar = await published();
    expect(ar['rtl'], isTrue);
    expect((ar['strings'] as Map)['done'], 'تم');
    expect((ar['prayer'] as Map)['name'], 'العصر');

    await LogActions(EventLog(db), clock, dayClock).log(
      EventKind.stateStarted,
      ref: const ItemRef.none(),
      payload: const {'type': 'excused'},
    );
    final excused = await published();
    expect(excused['prayer'], isNull);
    expect(
      (excused['next'] as List).where((e) => (e as Map)['kind'] == 'prayer'),
      isEmpty,
    );
  });

  test('a publish failure never stops the notification run', () async {
    final log = debugPrint; // the failure is logged: keep the output clean
    final printed = <String?>[];
    debugPrint = (m, {wrapWidth}) => printed.add(m);
    addTearDown(() => debugPrint = log);
    widgets.fail = true;
    await ItemRepository(db).create(
      const Item(
        id: 'met',
        kind: ItemKind.intake,
        name: 'met',
        timings: [FixedTiming(ClockRef(20, 0))],
        repeat: DailyRepeat(),
        startDate: from,
        critical: true,
      ),
      from,
    );
    final c = await start();
    await c.read(notificationSchedulerProvider).runNow();
    expect(notifications.scheduled, isNotEmpty);
    expect(printed.join(), contains('widget'));
  });

  test('a failed build clears the widget, then reports it', () async {
    // The last snapshot must not stay up: it may name a prayer after
    // Excused began.
    final publisher = WidgetPublisher(
      platform: widgets,
      settings: settings,
      loadDay: () async => throw StateError('a corrupt row'),
      clock: clock,
    );
    await expectLater(publisher.publish(), throwsStateError);
    expect(widgets.saved, ['']);
    expect(widgets.refreshes, 1);
  });

  test('no location: the widget is cleared', () async {
    final c = await start(located: false);
    await c.read(notificationSchedulerProvider).runNow();
    expect(widgets.saved.last, '');
    expect(widgets.refreshes, greaterThan(0));
  });
}
