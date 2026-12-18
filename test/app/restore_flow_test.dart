import 'dart:io';

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryExecutorUser, QueryInterceptor;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/now_controller.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/app/ui_providers.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';

/// Counts every use of one connection.
class _Conn extends QueryInterceptor {
  int uses = 0;
  @override
  Future<bool> ensureOpen(QueryExecutor executor, QueryExecutorUser user) {
    uses++;
    return super.ensureOpen(executor, user);
  }
}

void main() {
  late tz.Location rz;
  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
  });

  const from = CivilDate(2026, 12, 1);
  const day = CivilDate(2026, 12, 14);
  tz.TZDateTime t(int h, [int m = 0]) => tz.TZDateTime(rz, 2026, 12, 14, h, m);
  Item item(String id, ItemKind kind, ClockRef at) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: [FixedTiming(at)],
    repeat: const DailyRepeat(),
    startDate: from,
    critical: kind == ItemKind.intake,
  );
  const metformin = ItemRef.item('metformin');

  late Directory dir;
  late FakePlatform platform;
  late List<_Conn> conns;
  late ProviderContainer c;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('mizan_restore');
    platform = FakePlatform();
    conns = [];
    c = ProviderContainer(
      overrides: [
        databaseFileProvider.overrideWithValue(
          File('${dir.path}/mizan.sqlite'),
        ),
        exportDirProvider.overrideWithValue(
          Directory('${dir.path}/exports')..createSync(),
        ),
        databaseExecutorProvider.overrideWithValue((f) {
          final conn = _Conn();
          conns.add(conn);
          return NativeDatabase(f).interceptWith(conn);
        }),
        clockProvider.overrideWithValue(FakeClock(t(8, 5))),
        contentProvider.overrideWithValue(
          const AsyncData(ContentBundle(seasons: SeasonPack([]), paths: {})),
        ),
        notificationPlatformProvider.overrideWithValue(platform),
        widgetPlatformProvider.overrideWithValue(FakeWidgetPlatform()),
      ],
    );
    // As bootstrap does: the scheduler lives as long as the app.
    c.listen(notificationSchedulerProvider, (_, _) {});
  });
  tearDown(() async {
    c.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 50)); // close
    dir.deleteSync(recursive: true);
  });

  Future<void> seed() async {
    await c
        .read(itemRepositoryProvider)
        .create(item('metformin', ItemKind.intake, const ClockRef(8, 0)), from);
    final s = c.read(settingsRepositoryProvider);
    await s.saveLocation(const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'));
    await s.savePrayerSettings(
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
  }

  List<String> titles() => [for (final n in platform.scheduled) n.title];

  test('restore: the providers reopen on the imported file and the '
      'scheduler replaces the plan; the old connection is never used '
      'again', () async {
    await seed();
    var queue = <String>[];
    c.listen<AsyncValue<NowView>>(nowViewProvider, (_, v) {
      if (v case AsyncData(:final value) when !v.isLoading) {
        queue = [for (final x in value.queue.cards) x.ref.key];
      }
    }, fireImmediately: true);
    await (await c.read(logActionsProvider.future)).log(
      EventKind.taken,
      ref: metformin,
      occurrenceKey: occurrenceKey(metformin, day, 0),
    );
    final backup = (await c.read(backupServiceProvider).exportJson()).copySync(
      '${dir.path}/shared.json',
    );

    // After the export: a new item, and the dose undone.
    await c
        .read(itemRepositoryProvider)
        .create(item('call', ItemKind.task, const ClockRef(14, 0)), from);
    final taken = (await c.read(eventsProvider.future)).events.single;
    await (await c.read(logActionsProvider.future)).undo(taken.id);
    await eventually(() => queue.contains('item:metformin') ? true : null);
    await c.read(notificationSchedulerProvider).runNow();
    expect(titles(), contains('Coming up: call'));
    final old = c.read(databaseProvider);
    final cancels = platform.cancels;

    final r = await c.read(backupServiceProvider).importJson(backup);
    expect(r.ok, isTrue, reason: '${r.error} ${r.detail}');
    final oldUses = conns.first.uses;

    await eventually(() => queue.isEmpty ? true : null); // dose taken again
    final events = await c.read(eventsProvider.future);
    expect([for (final e in events.events) e.id], [taken.id]);
    expect((await c.read(itemsProvider.future)).keys, ['metformin']);
    await eventually(
      () => platform.cancels > cancels && platform.scheduled.isNotEmpty
          ? true
          : null,
    );
    expect(titles(), isNot(contains('Coming up: call')));

    expect(c.read(databaseProvider), isNot(same(old)));
    expect(conns.length, 2);
    expect(conns.first.uses, oldUses, reason: 'old connection used');
  });

  test('an edit, an undo, a stop and a location change each re-plan the '
      'notifications, as a log does', () async {
    await seed();
    final items = c.read(itemRepositoryProvider);
    final call = item(
      'call',
      ItemKind.task,
      const ClockRef(14, 0),
    ).copyWith(repeat: const OnceRepeat(day));
    await items.create(call, from);
    await c.read(notificationSchedulerProvider).runNow();
    expect(titles(), contains('Coming up: call'));
    Future<void> until(bool Function(List<String>) ok) =>
        eventually(() => ok(titles()) ? true : null);

    await items.update(call.copyWith(name: 'ring'), day);
    await until((t) => t.contains('Coming up: ring'));
    final log = await c.read(logActionsProvider.future);
    final done = await log.log(
      EventKind.done,
      ref: const ItemRef.item('call'),
      occurrenceKey: occurrenceKey(const ItemRef.item('call'), day, 0),
    );
    await until((t) => !t.contains('Coming up: ring'));
    await log.undo(done.id);
    await until((t) => t.contains('Coming up: ring'));
    await items.archive('call', day);
    await until((t) => !t.contains('Coming up: ring'));

    final cancels = platform.cancels;
    await c
        .read(settingsRepositoryProvider)
        .saveLocation(
          const GeoLocation(21.4225, 39.8262, 'Asia/Riyadh'),
          cityLabel: 'Makkah',
        );
    await eventually(() => platform.cancels > cancels ? true : null);
    expect(titles(), isNotEmpty);
  });

  test('delete all: the next scheduler run cancels every alarm and '
      'schedules nothing; no copies are left', () async {
    await seed();
    await c.read(notificationSchedulerProvider).runNow();
    expect(platform.scheduled, isNotEmpty);
    await c.read(backupServiceProvider).exportJson();
    File('${dir.path}/mizan.sqlite.pre-import').writeAsStringSync('old');

    await c.read(backupServiceProvider).deleteAll();
    final cancels = platform.cancels;
    await c.read(notificationSchedulerProvider).runNow();
    expect(platform.cancels, cancels + 1);
    expect(platform.scheduled, isEmpty);
    expect(File('${dir.path}/mizan.sqlite.pre-import').existsSync(), isFalse);
    expect(Directory('${dir.path}/exports').listSync(), isEmpty);
    expect(await c.read(settingsRepositoryProvider).location(), isNull);
  });
}
