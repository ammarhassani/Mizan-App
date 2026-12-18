import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/bootstrap.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/headless.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/app/ui_providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/widget_actions.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';

class _Zone extends DeviceTimeZone {
  @override
  Future<String> build() async => 'Asia/Riyadh';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const from = CivilDate(2026, 12, 1), today = CivilDate(2026, 12, 14);
  late tz.Location rz;
  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
  });

  late File file;
  late FakeClock clock;
  late FakeWidgetPlatform widgets;

  Future<T> withDb<T>(Future<T> Function(MizanDatabase db) body) async {
    final db = MizanDatabase(NativeDatabase(file));
    try {
      return await body(db);
    } finally {
      await db.close();
    }
  }

  Item habit(String id, Timing t) => Item(
    id: id,
    kind: ItemKind.habit,
    name: id,
    timings: [t],
    repeat: const DailyRepeat(),
    startDate: from,
    habitClass: HabitClass.life,
  );
  const anytime = AnytimeTiming(AnytimePeriod.day);

  setUp(() async {
    final dir = Directory.systemTemp.createTempSync('mizan_widget_actions');
    // Registered first, so it runs after every test's own tear-downs.
    addTearDown(() => dir.deleteSync(recursive: true));
    file = File('${dir.path}/mizan.sqlite');
    // 10:05 in Riyadh: the walk is due; Dhuhr (11:48) is not yet.
    clock = FakeClock(tz.TZDateTime(rz, 2026, 12, 14, 10, 5));
    widgets = FakeWidgetPlatform();
    await withDb((db) async {
      final items = ItemRepository(db);
      for (final i in [
        habit('walk', const FixedTiming(ClockRef(10, 0))),
        habit('read', const FixedTiming(ClockRef(16, 0))), // later today
        habit('quran', anytime),
        Item(
          id: 'met',
          kind: ItemKind.intake,
          name: 'met',
          timings: const [FixedTiming(ClockRef(10, 0))],
          repeat: const DailyRepeat(),
          startDate: from,
          critical: true,
        ),
        Item(
          id: 'water',
          kind: ItemKind.intake,
          name: 'water',
          timings: const [anytime],
          repeat: const DailyRepeat(),
          startDate: from,
          amountType: AmountType.measure,
          unit: 'L',
          target: 2,
          quickAdds: const [0.25, 0.5],
        ),
      ]) {
        await items.create(i, from);
      }
      final s = SettingsRepository(db);
      await s.saveLocation(
        const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
        cityLabel: 'Riyadh',
      );
      await s.savePrayerSettings(
        PrayerSettings.defaults(method: CalcMethod.ummAlQura),
      );
    });
  });

  List<Override> fakes() => [
    databaseExecutorProvider.overrideWithValue(NativeDatabase.new),
    clockProvider.overrideWithValue(clock),
    notificationPlatformProvider.overrideWithValue(FakePlatform()),
    widgetPlatformProvider.overrideWithValue(widgets),
    contentProvider.overrideWithValue(
      const AsyncData(ContentBundle(seasons: SeasonPack([]), paths: {})),
    ),
  ];

  Uri widgetUri(String action, Map<String, String> q) => Uri(
    scheme: 'mizan',
    host: 'widget',
    path: '/$action',
    queryParameters: q,
  );
  Uri done(String id, {CivilDate day = today, String? occ}) =>
      widgetUri('done', {
        'item': id,
        'occ': occ ?? occurrenceKey(ItemRef.item(id), day, 0),
        'day': day.toIso(),
      });
  Uri add(String id, String amount) =>
      widgetUri('add', {'item': id, 'amount': amount, 'day': today.toIso()});

  /// [uri] answered as the callback does: booted headless, then replanned.
  Future<WidgetActionResult> tap(Uri? uri) => runHeadless(
    (c) async {
      final r = await handleWidgetUri(c, uri);
      await c.read(notificationSchedulerProvider).runNow();
      return r;
    },
    database: file,
    overrides: fakes(),
  );

  Future<List<LogEvent>> logged() => withDb((db) => EventLog(db).all());

  /// The items a snapshot offers a Done or a quick-add for.
  Set<String?> offered(Map<String, Object?> s) => {
    for (final e in s['next'] as List)
      if ((e as Map)['action'] case final String u)
        Uri.parse(u).queryParameters['item'],
    for (final r in s['today'] as List) ...[
      if ((r as Map)['action'] case final String u)
        Uri.parse(u).queryParameters['item'],
      if (r['add'] case {'uri': final String u})
        Uri.parse(u).queryParameters['item'],
    ],
  };

  test('done logs once', () async {
    // A due timed habit, the widget's Next.
    expect(await tap(done('walk')), WidgetActionResult.logged);
    final e = (await logged()).single;
    expect(e.kind, EventKind.done);
    expect(e.ref, const ItemRef.item('walk'));
    expect(
      e.occurrenceKey,
      occurrenceKey(const ItemRef.item('walk'), today, 0),
    );
    expect(e.mizanDay, today);

    // One coming later today: the widget shows the next card with its Done.
    expect(await tap(done('read')), WidgetActionResult.logged);

    // A row of Today's list, through the callback: the republish that
    // follows already has it done.
    widgets.saved.clear();
    await widgetCallback(done('quran'), database: file, overrides: fakes());
    expect([
      for (final e in await logged()) e.ref.id,
    ], unorderedEquals(['walk', 'read', 'quran']));
    expect(widgets.saved, isNotEmpty);
    expect(offered(widgets.last), isNot(contains('quran')));
    expect(offered(widgets.last), contains('water'));
  });

  test('stale taps log nothing', () async {
    expect(await tap(done('walk')), WidgetActionResult.logged);
    // The same tap again.
    expect(await tap(done('walk')), WidgetActionResult.stale);
    // A stopped item.
    await withDb((db) => ItemRepository(db).archive('quran', today));
    expect(await tap(done('quran')), WidgetActionResult.stale);
    // Yesterday's tap, after Fajr rolled the Mizan day.
    clock.set(tz.TZDateTime(rz, 2026, 12, 15, 6));
    expect(await tap(done('read')), WidgetActionResult.stale);
    expect(await logged(), hasLength(1));
  });

  test('before Fajr the Mizan day is still yesterday', () async {
    // The control for the 06:00 tap above: Fajr rolls the day, not midnight.
    // (The 16:00 read has closed by 03:00; the anytime Quran is open.)
    clock.set(tz.TZDateTime(rz, 2026, 12, 15, 3));
    expect(await tap(done('quran')), WidgetActionResult.logged);
    expect((await logged()).single.mizanDay, today);
  });

  test('critical and prayers are refused', () async {
    expect(await tap(done('met')), WidgetActionResult.refused);
    expect(
      await tap(
        done(
          'dhuhr',
          occ: occurrenceKey(ItemRef.prayer(PrayerId.dhuhr), today, 0),
        ),
      ),
      WidgetActionResult.refused,
    );
    expect(await logged(), isEmpty);
  });

  test('quick add', () async {
    expect(await tap(add('water', '0.25')), WidgetActionResult.logged);
    final e = (await logged()).single;
    expect(e.kind, EventKind.amountAdded);
    expect(e.amount, 0.25);
    expect(
      e.occurrenceKey,
      occurrenceKey(const ItemRef.item('water'), today, 0),
    );
    expect(await tap(add('water', '0.3')), WidgetActionResult.invalid);
    expect(await logged(), hasLength(1));
  });

  test('malformed URIs', () async {
    for (final uri in [
      widgetUri('done', {
        'occ': occurrenceKey(const ItemRef.item('walk'), today, 0),
        'day': today.toIso(),
      }),
      widgetUri('explode', {'item': 'walk', 'day': today.toIso()}),
      // Another item's occurrence.
      done('quran', occ: occurrenceKey(const ItemRef.item('walk'), today, 0)),
      null,
    ]) {
      expect(await tap(uri), WidgetActionResult.invalid, reason: '$uri');
    }
    expect(await logged(), isEmpty);
  });

  test('the app sees a widget write', () async {
    final app = await boot(
      database: file,
      exports: Directory('${file.parent.path}/exports'),
      overrides: [...fakes(), deviceTimeZoneProvider.overrideWith(_Zone.new)],
    );
    addTearDown(() async {
      await app.container.read(databaseProvider).close();
      app.dispose();
    });
    NowView? view;
    app.container.listen(
      nowViewProvider,
      (_, v) => view = v.value ?? view,
      fireImmediately: true,
    );
    bool? walkShown() =>
        view?.queue.cards.any((c) => c.ref == const ItemRef.item('walk'));
    await eventually(() => walkShown() == true ? true : null);

    await widgetCallback(done('walk'), database: file, overrides: fakes());
    app.onResume();
    await eventually(() => walkShown() == false ? true : null);
  });
}
