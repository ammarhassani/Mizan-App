import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/now_controller.dart';
import 'package:mizan/app/providers.dart' show SetupRequired;
import 'package:mizan/app/notification_scheduler.dart';
import 'package:mizan/data/corrupt_data.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/adhan_sounds.dart';
import 'package:mizan/services/notification_service.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';

void main() {
  late tz.Location rz;
  late DayClock dayClock;
  late CopyPack copy;
  setUpAll(() {
    initEngineTimeZones();
    copy = CopyPack.fromJson({
      'notifications':
          (jsonDecode(
                    File(
                      'assets/content/copy/notifications.json',
                    ).readAsStringSync(),
                  )
                  as Map)
              .cast(),
    });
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
  Object? loadError; // thrown by loadDay when set
  late SettingsRepository settings;
  setUp(() {
    db = MizanDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    platform = FakePlatform();
    settings = SettingsRepository(db);
    loadError = null;
  });

  NotificationService service(
    List<Item> items, {
    Locale? deviceLocale,
    Future<CopyPack> Function()? copyOf,
    List<AdhanSound> sounds = const [],
  }) {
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
      loadDay: () async => loadError == null ? loader : throw loadError!,
      logActions: () async =>
          LogActions(EventLog(db), FakeClock(t(8, 5)), dayClock),
      deviceLocale: () => deviceLocale ?? const Locale('en'),
      copy: copyOf ?? () async => copy,
      adhanSounds: () => sounds,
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

  test(
    'no location (after delete all): every pending alarm is cancelled',
    () async {
      final s = service([metformin()]);
      await s.reschedule(from: t(6));
      expect(platform.scheduled, isNotEmpty);
      loadError = const SetupRequired();
      await s.reschedule(from: t(6));
      expect(platform.cancels, 2);
      expect(platform.scheduled, isEmpty);
    },
  );

  test(
    'a corrupt row keeps the existing plan (medicine keeps firing)',
    () async {
      final s = service([metformin()]);
      await s.reschedule(from: t(6));
      final before = platform.scheduled.length;
      loadError = CorruptDataException('events', 'x', 'bad');
      await expectLater(
        s.reschedule(from: t(6)),
        throwsA(isA<CorruptDataException>()),
      );
      expect(platform.cancels, 1);
      expect(platform.scheduled.length, before);
    },
  );

  test('zero items: everything cancelled, nothing scheduled', () async {
    await service([]).reschedule(from: t(6));
    expect(platform.cancels, 1);
    expect(platform.scheduled, isEmpty);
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

  test(
    'adhan sound: a saved one that is not cleared plays the default',
    () async {
      const m = AdhanSound(
        id: 'makkah',
        androidRaw: 'makkah',
        iosFile: 'makkah.caf',
      );
      Future<String> played(String saved, List<AdhanSound> cleared) async {
        await settings.saveNotificationPrefs(
          NotificationPrefs(adhan: {PrayerId.fajr: true}, adhanSound: saved),
        );
        platform.scheduled.clear();
        await service([], sounds: cleared).reschedule(from: t(0));
        return platform.scheduled
            .firstWhere((n) => n.channel == NotificationChannel.adhan)
            .sound;
      }

      expect(await played('ghost', const []), 'default');
      expect(await played('ghost', const [m]), 'default');
      expect(await played('makkah', const [m]), 'makkah');
    },
  );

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

  test('no saved language: the device language if ar or en, else en', () async {
    Future<String> title(Locale l) async {
      await service([metformin()], deviceLocale: l).reschedule(from: t(6));
      return critical().title;
    }

    expect(await title(const Locale('ar', 'SA')), 'تذكير');
    expect(await title(const Locale('fr')), 'Reminder');
    await settings.saveLanguageCode('en');
    expect(await title(const Locale('ar')), 'Reminder');
  });

  test('SKIPPED logs doseSkipped, DONE logs done', () async {
    final s = service([
      metformin(),
      item('call', ItemKind.task, const FixedTiming(ClockRef(14, 0))),
    ]);
    await s.init();
    await s.reschedule(from: t(6));
    final task = platform.scheduled.firstWhere(
      (n) => n.channel == NotificationChannel.task,
    );
    expect(task.actionIds, ['DONE']);
    platform.tap(NotificationAction('SKIPPED', critical().payload));
    platform.tap(NotificationAction('DONE', task.payload));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final kinds = [for (final e in await EventLog(db).all()) e.kind];
    expect(kinds, unorderedEquals([EventKind.doseSkipped, EventKind.done]));
    await s.dispose();
  });

  test('a bad action payload is ignored, never thrown', () async {
    final s = service([metformin()]);
    await s.init();
    platform.tap(const NotificationAction('TAKEN', 'not json'));
    platform.tap(const NotificationAction('TAKEN', '{"ref":"bogus"}'));
    platform.tap(const NotificationAction('TAKEN', '{"ref":"item:x"}'));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(await EventLog(db).all(), isEmpty);
    await s.dispose();
  });

  test('a launch action (app was closed) is logged exactly once', () async {
    final s = service([metformin()]);
    await s.reschedule(from: t(6));
    platform.launch = NotificationAction('TAKEN', critical().payload);
    await s.init();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect((await EventLog(db).all()).single.kind, EventKind.taken);
    await s.dispose();
  });

  test('the launch action is handled once per process, even when the '
      'service is rebuilt (DB swap)', () async {
    final s = service([metformin()]);
    await s.reschedule(from: t(6));
    platform.launch = NotificationAction('TAKEN', critical().payload);
    await s.init();
    await s.init();
    final rebuilt = service([metformin()]);
    await rebuilt.init();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect((await EventLog(db).all()).length, 1);
    await s.dispose();
    await rebuilt.dispose();
  });

  test('non-exact stays inexact even when exact alarms are allowed', () async {
    await service([
      item('call', ItemKind.task, const FixedTiming(ClockRef(14, 0))),
    ]).reschedule(from: t(6));
    expect(
      platform.scheduled
          .firstWhere((n) => n.channel == NotificationChannel.task)
          .exact,
      isFalse,
    );
  });

  test('a failing exact schedule retries inexact and continues', () async {
    platform.failExact = true;
    await service([
      metformin(),
      item('call', ItemKind.task, const FixedTiming(ClockRef(14, 0))),
    ]).reschedule(from: t(6));
    final crit = platform.scheduled.where(
      (n) => n.channel == NotificationChannel.critical,
    );
    expect(crit, isNotEmpty);
    expect(crit.every((n) => !n.exact), isTrue);
    expect(
      platform.scheduled.any((n) => n.channel == NotificationChannel.task),
      isTrue,
    );
  });

  group('wording (plan 05 rotations)', () {
    /// [templateId]'s variants for the Mizan day of [n], in [lang], with
    /// the placeholders filled from [fill].
    String rotated(
      String templateId,
      ScheduledNotification n,
      Map<String, String> fill, {
      String lang = 'en',
    }) {
      var v = copy.rotation(templateId, dayClock.mizanDayOf(n.at))[lang]!;
      fill.forEach((k, x) => v = v.replaceAll('{$k}', x));
      return v;
    }

    ScheduledNotification of(NotificationChannel c) =>
        platform.scheduled.firstWhere((n) => n.channel == c);

    test('each body is the day\'s variant: {prayer} named, {name} filled, '
        'no placeholder left', () async {
      await settings.saveNotificationPrefs(
        NotificationPrefs(adhan: {PrayerId.fajr: true}),
      );
      await service([
        metformin(),
        item('call', ItemKind.task, const FixedTiming(ClockRef(14, 0))),
      ]).reschedule(from: t(0, 30));
      final adhan = of(NotificationChannel.adhan);
      expect(adhan.body, rotated('adhan', adhan, {'prayer': 'Fajr'}));
      final task = of(NotificationChannel.task);
      expect(task.body, rotated('task.upcoming', task, {'name': 'call'}));
      // Generic on the lock screen: no name in the title or the body.
      expect(critical().body, rotated('reminder.generic', critical(), {}));
      for (final n in platform.scheduled) {
        expect(n.body, isNot(contains('{')), reason: n.title);
      }
    });

    test('Arabic: the prayer\'s Arabic name, never its id', () async {
      await settings.saveLanguageCode('ar');
      await settings.saveNotificationPrefs(
        NotificationPrefs(adhan: {PrayerId.fajr: true}),
      );
      await service([]).reschedule(from: t(0, 30));
      final adhan = of(NotificationChannel.adhan);
      expect(adhan.body, contains('الفجر'));
      expect(adhan.body, isNot(contains('fajr')));
      expect(
        adhan.body,
        rotated('adhan', adhan, {'prayer': 'الفجر'}, lang: 'ar'),
      );
    });

    Item anytime(String id, String name, ItemKind kind, {bool crit = false}) =>
        item(
          id,
          kind,
          const AnytimeTiming(AnytimePeriod.day),
          critical: crit,
        ).copyWith(name: name);

    final due = [
      anytime('quran', 'Quran wird', ItemKind.habit),
      anytime('vitd', 'Vitamin D', ItemKind.intake),
      anytime('insulin', 'Insulin', ItemKind.intake, crit: true),
      anytime('inhaler', 'Inhaler', ItemKind.intake, crit: true),
    ];

    test(
      'digest: lists what is due, never a critical intake by name',
      () async {
        await service(due).reschedule(from: t(0, 30));
        final d = of(NotificationChannel.digest);
        final names = 'Vitamin D, Quran wird, and 2 more';
        expect(d.body, rotated('digest', d, {'count': '4', 'names': names}));
        for (final n in platform.scheduled) {
          expect('${n.title} ${n.body}', isNot(contains('Insulin')));
          expect('${n.title} ${n.body}', isNot(contains('Inhaler')));
        }
      },
    );

    test('digest with only critical intake open: the title alone, never '
        '"Up next (1): and 1 more" (M5)', () async {
      await service([
        anytime('insulin', 'Insulin', ItemKind.intake, crit: true),
      ]).reschedule(from: t(0, 30));
      final d = of(NotificationChannel.digest);
      expect(d.title, '1 reminder');
      expect(d.body, isNull);
    });

    test('digest in Arabic with Arabic digits: the Arabic comma, every '
        'number Arabic-Indic', () async {
      await settings.saveLanguageCode('ar');
      await settings.saveArabicDigits(true);
      await service(due).reschedule(from: t(0, 30));
      final d = of(NotificationChannel.digest);
      expect(
        d.body,
        rotated('digest', d, {
          'count': '٤',
          'names': 'Vitamin D، Quran wird، و٢ غيرها',
        }, lang: 'ar'),
      );
      expect(d.body, isNot(matches(RegExp('[0-9]'))));
    });

    test('muhasabah: rotated text; a tap opens the muhasabah screen; a '
        'plain tap on a dose opens nothing and logs nothing', () async {
      await settings.saveNotificationPrefs(
        NotificationPrefs(muhasabahReminder: true),
      );
      final s = service([metformin()]);
      await s.init();
      await s.reschedule(from: t(6));
      final m = platform.scheduled.firstWhere(
        (n) => n.payload?.contains('muhasabah') ?? false,
      );
      expect(m.title, 'Muhasabah');
      expect(m.body, rotated('muhasabah', m, {}));
      platform.tap(
        NotificationAction(NotificationAction.open, critical().payload),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(s.opens.value, isNull);
      platform.tap(NotificationAction(NotificationAction.open, m.payload));
      await eventually(() => s.opens.value);
      expect(s.opens.value, 'muhasabah');
      expect(await EventLog(db).all(), isEmpty);
      await s.dispose();
    });

    test('an empty variant sends no empty body: the title alone', () async {
      const blank = CopyPack(
        rotations: {
          'reminder.generic': [
            {'en': '  ', 'ar': ''},
          ],
        },
      );
      await service([
        metformin(),
      ], copyOf: () async => blank).reschedule(from: t(6));
      expect(critical().title, 'Reminder');
      expect(critical().body, isNull);
    });

    test('content unreadable: the ARB title alone, never a throw', () async {
      await service(
        [metformin()],
        copyOf: () async => throw const FormatException('bad'),
      ).reschedule(from: t(6));
      expect(critical().title, 'Reminder');
      expect(critical().body, isNull);
    });
  });

  test('channels are named in the language; a language change re-inits '
      'the platform with new labels', () async {
    final s = service([metformin()]);
    await s.init();
    expect(
      platform.channelNames[NotificationChannel.critical],
      'Critical reminders',
    );
    expect(platform.actionLabels[NotificationAction.taken], 'Taken');
    await s.reschedule(from: t(6));
    expect(platform.initCalls, 1);

    await settings.saveLanguageCode('ar');
    await s.reschedule(from: t(6));
    expect(platform.initCalls, 2);
    expect(
      platform.channelNames[NotificationChannel.critical],
      'التذكيرات المهمة',
    );
    expect(platform.channelNames[NotificationChannel.adhan], 'الأذان');
    expect(platform.actionLabels[NotificationAction.taken], 'أخذتها');
    await s.reschedule(from: t(6));
    expect(platform.initCalls, 2, reason: 'same language: no re-init');
    await s.dispose();
  });

  test(
    'ensurePermission marks notifications as asked, denied or not',
    () async {
      platform.granted = false;
      expect(await settings.notificationsAsked(), isFalse);
      expect(await service([]).ensurePermission(), isFalse);
      expect(await settings.notificationsAsked(), isTrue);
    },
  );

  group('scheduler', () {
    test('first run inits the service exactly once', () async {
      final sch = NotificationScheduler(
        service([metformin()]),
        FakeClock(t(6)),
      );
      await sch.runNow();
      await sch.runNow();
      expect(platform.initCalls, 1);
      expect(platform.scheduled, isNotEmpty);
      sch.dispose();
    });

    test('a granted permission prompt schedules at once', () async {
      platform
        ..granted = false
        ..grantOnRequest = true;
      final sch = NotificationScheduler(
        service([metformin()]),
        FakeClock(t(6)),
      );
      await sch.runNow();
      expect(platform.scheduled, isEmpty);
      expect(await sch.ensurePermission(), isTrue);
      expect(platform.permissionRequests, 1);
      expect(platform.scheduled, isNotEmpty);
      sch.dispose();
    });

    test('overlapping runs leave only the latest plan pending', () async {
      var items = [
        item('alpha', ItemKind.task, const FixedTiming(ClockRef(14, 0))),
        item('beta', ItemKind.task, const FixedTiming(ClockRef(15, 0))),
      ];
      DayContextLoader loaderOf() => DayContextLoader(
        clock: dayClock,
        items: {
          for (final i in items)
            i.id: ItemHistory(i.id, [ItemRevision(start, i)]),
        },
        events: EffectiveEvents(const []),
        seasons: const SeasonPack([]),
      );
      final svc = NotificationService(
        platform: platform,
        settings: settings,
        loadDay: () async => loaderOf(),
        logActions: () async =>
            LogActions(EventLog(db), FakeClock(t(8, 5)), dayClock),
      );
      final sch = NotificationScheduler(svc, FakeClock(t(6)));
      platform.scheduleDelay = const Duration(milliseconds: 20);
      final a = sch.runNow();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      items = [items[1]];
      final b = sch.runNow();
      await Future.wait([a, b]);
      final titles = [for (final n in platform.scheduled) n.title];
      expect(titles, isNotEmpty);
      expect(
        titles.every((x) => x.contains('beta')),
        isTrue,
        reason: '$titles',
      );
      sch.dispose();
    });
  });
}
