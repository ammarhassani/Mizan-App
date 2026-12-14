import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/now_controller.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/notification_service.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

class FakePlatform implements NotificationPlatform {
  bool granted = true, exactAllowed = true;
  int permissionRequests = 0, cancels = 0;
  final scheduled = <ScheduledNotification>[];
  final _actions = StreamController<NotificationAction>.broadcast();

  @override
  Stream<NotificationAction> get actions => _actions.stream;
  void tap(NotificationAction a) => _actions.add(a);

  @override
  Future<void> init({required Map<String, String> actionLabels}) async {}
  @override
  Future<bool> permissionGranted() async => granted;
  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return granted;
  }

  @override
  Future<bool> exactAlarmsAllowed() async => exactAllowed;
  @override
  Future<void> requestExactAlarms() async {}
  @override
  Future<void> cancelAll() async {
    cancels++;
    scheduled.clear();
  }

  @override
  Future<void> schedule(ScheduledNotification n) async => scheduled.add(n);
}

void main() {
  late tz.Location rz;
  late DayClock dayClock;
  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
    dayClock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
  });

  const start = CivilDate(2026, 12, 1);
  const day = CivilDate(2026, 12, 14);
  tz.TZDateTime t(int h, [int m = 0]) => tz.TZDateTime(rz, 2026, 12, 14, h, m);

  Item item(
    String id,
    ItemKind kind,
    Timing timing, {
    bool critical = false,
    bool lock = false,
  }) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: [timing],
    repeat: const DailyRepeat(),
    startDate: start,
    critical: critical,
    showNameOnLockScreen: lock,
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
  );

  late MizanDatabase db;
  late FakePlatform platform;
  late SettingsRepository settings;
  setUp(() {
    db = MizanDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    platform = FakePlatform();
    settings = SettingsRepository(db);
  });

  NotificationService service(List<Item> items) {
    final loader = DayContextLoader(
      clock: dayClock,
      items: {
        for (final i in items)
          i.id: ItemHistory(i.id, [ItemRevision(start, i)]),
      },
      events: EffectiveEvents(const []),
      seasons: const SeasonPack([]),
    );
    return NotificationService(
      platform: platform,
      settings: settings,
      loadDay: () async => loader,
      logActions: () async =>
          LogActions(EventLog(db), FakeClock(t(8, 5)), dayClock),
    );
  }

  Item metformin({bool lock = false}) => item(
    'metformin',
    ItemKind.intake,
    const FixedTiming(ClockRef(8, 0)),
    critical: true,
    lock: lock,
  );
  ScheduledNotification critical() => platform.scheduled.firstWhere(
    (n) => n.channel == NotificationChannel.critical,
  );

  test('a crowded plan stays within the 64 budget, critical first', () async {
    final tasks = [
      for (var i = 0; i < 60; i++)
        item(
          'task$i',
          ItemKind.task,
          FixedTiming(ClockRef(9 + i % 12, i % 60)),
        ),
    ];
    await service([metformin(), ...tasks]).reschedule(from: t(6));
    expect(platform.scheduled.length, lessThanOrEqualTo(64));
    expect(platform.scheduled.length, greaterThan(40));
    expect(
      platform.scheduled.where(
        (n) => n.channel == NotificationChannel.critical,
      ),
      isNotEmpty,
    );
  });

  test('critical is exact when allowed, inexact when not', () async {
    final s = service([metformin()]);
    await s.reschedule(from: t(6));
    expect(critical().exact, isTrue);
    platform.exactAllowed = false;
    await s.reschedule(from: t(6));
    expect(critical().exact, isFalse);
  });

  test('permission denied: no scheduling, no request, no throw', () async {
    platform.granted = false;
    await service([metformin()]).reschedule(from: t(6));
    expect(platform.scheduled, isEmpty);
    expect(platform.cancels, 0);
    expect(platform.permissionRequests, 0);
  });

  test('ensurePermission is the only requester', () async {
    platform.granted = false;
    expect(await service([]).ensurePermission(), isFalse);
    expect(platform.permissionRequests, 1);
  });

  test('rescheduling twice yields identical ids', () async {
    final s = service([
      metformin(),
      item('call', ItemKind.task, const FixedTiming(ClockRef(14, 0))),
    ]);
    await s.reschedule(from: t(6));
    final first = [for (final n in platform.scheduled) n.id];
    await s.reschedule(from: t(6));
    expect([for (final n in platform.scheduled) n.id], first);
    expect(first.toSet().length, first.length);
  });

  test('FNV-1a ids are stable (published test vectors, 31-bit)', () {
    expect(notificationId(''), 0x011c9dc5);
    expect(notificationId('a'), 0x640c292c);
  });

  test('TAKEN appends a taken event with the occurrence key', () async {
    final s = service([metformin()]);
    await s.init();
    await s.reschedule(from: t(6));
    final n = critical();
    expect(n.actionIds, ['TAKEN', 'SKIPPED']);
    platform.tap(NotificationAction('TAKEN', n.payload));
    late List<LogEvent> events;
    for (var i = 0; i < 200; i++) {
      events = await EventLog(db).all();
      if (events.isNotEmpty) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(events.single.kind, EventKind.taken);
    expect(
      events.single.occurrenceKey,
      occurrenceKey(const ItemRef.item('metformin'), day, 0),
    );
    await s.dispose();
  });

  test('payload carries the ref and occurrence key', () async {
    await service([metformin()]).reschedule(from: t(6));
    final p = jsonDecode(critical().payload!) as Map;
    expect(p['ref'], 'item:metformin');
    expect(p['occurrenceKey'], isA<String>());
  });

  test('lock-screen text is generic unless the user opted in', () async {
    await service([metformin()]).reschedule(from: t(6));
    expect(critical().title, 'Reminder');
    await service([metformin(lock: true)]).reschedule(from: t(6));
    expect(critical().title, 'Reminder: metformin');
  });

  test('Arabic text with Arabic digits when settings say so', () async {
    await settings.saveLanguageCode('ar');
    await settings.saveArabicDigits(true);
    await settings.saveNotificationPrefs(
      NotificationPrefs(adhan: {PrayerId.fajr: true}),
    );
    final tasks = [
      for (var i = 0; i < 5; i++)
        item('t$i', ItemKind.habit, const AnytimeTiming(AnytimePeriod.day)),
    ];
    await service([
      metformin(),
      item('call', ItemKind.task, const FixedTiming(ClockRef(14, 0))),
      ...tasks,
    ]).reschedule(from: t(0, 30));
    String title(NotificationChannel c) =>
        platform.scheduled.firstWhere((n) => n.channel == c).title;
    expect(title(NotificationChannel.critical), 'تذكير');
    expect(title(NotificationChannel.task), 'قادم: call');
    expect(title(NotificationChannel.adhan), contains('الفجر'));
    final digest = title(NotificationChannel.digest);
    expect(digest, matches(RegExp('[٠-٩]')));
    expect(digest, isNot(matches(RegExp('[0-9]'))));
  });
}
