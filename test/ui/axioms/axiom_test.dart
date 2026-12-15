import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/now_controller.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/design/clay/wheel.dart';
import 'package:mizan/ui/axioms/axiom_editor.dart';
import 'package:mizan/ui/axioms/axiom_exceptions.dart';
import 'package:mizan/ui/axioms/axiom_list.dart';
import 'package:mizan/ui/wall.dart' show BackMark;
import 'package:mizan/ui/now/status_line.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../now/now_screen_test.dart' hide main;

void testAxiom(String d, Future<void> Function(WidgetTester) body) =>
    testWidgets(d, (tester) async {
      try {
        await body(tester);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }
    });

Future<void> open(WidgetTester tester, Widget screen) async {
  unawaited(
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push<void>(PageRouteBuilder<void>(pageBuilder: (_, _, _) => screen)),
  );
  await settle(tester);
}

Future<void> show(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, Finder f) async {
  await show(tester, f);
  expect(f.hitTestable(), findsOneWidget, reason: 'not reachable: $f');
  await tap(tester, f);
}

Future<void> turn(WidgetTester tester, Key k, int v) async {
  await show(tester, find.byKey(k));
  tester.widget<ClayWheel>(find.byKey(k)).onChanged(v);
  await tester.pump();
}

Future<void> clockTo(WidgetTester tester, Key k, int h, int m) async {
  await show(tester, find.byKey(k));
  tester.widget<ClockWheels>(find.byKey(k)).onChanged(h, m);
  await tester.pump();
}

Future<List<LogEvent>> exceptions(WidgetTester tester) async => [
  for (final e in await logged(tester))
    if (e.kind == EventKind.axiomOff || e.kind == EventKind.axiomHoursChanged)
      e,
];

Future<Item> storedItem(WidgetTester tester, String id) async =>
    (await tester.runAsync(() => ItemRepository(db).loadAll()))![id]!.latest;

void main() {
  setUpAll(loadContentAndFonts);

  group('pure', () {
    final work = makeItem('w', 'Uni', ItemKind.axiom, const [
      WindowTiming(ClockRef(9, 0), ClockRef(15, 0)),
    ], repeat: const WeekdaysRepeat({1, 2, 3}));

    test('the buffer widens the window; the raw minutes are kept', () {
      final d = AxiomDraft.of(work)
        ..before = 30
        ..after = 15;
      final item = axiomItem(d);
      expect(
        item.timings.single,
        const WindowTiming(ClockRef(8, 30), ClockRef(15, 15)),
      );
      expect(item.details['buffer'], {'before': 30, 'after': 15});
      final again = AxiomDraft.of(item);
      expect(again.before, 30);
      expect(again.after, 15);
      expect(again.blocks.single, (
        const ClockRef(9, 0),
        const ClockRef(15, 0),
      ));
    });

    test('no buffer, no details entry; an anchor widens by its offset', () {
      final d = AxiomDraft.of(
        work.copyWith(
          timings: const [
            WindowTiming(
              AnchorOffsetRef(SunriseAnchor(), Duration.zero),
              ClockRef(12, 0),
            ),
          ],
        ),
      );
      expect(axiomItem(d).details.containsKey('buffer'), isFalse);
      d.before = 20;
      expect(
        axiomItem(d).timings.single,
        const WindowTiming(
          AnchorOffsetRef(SunriseAnchor(), Duration(minutes: -20)),
          ClockRef(12, 0),
        ),
      );
    });

    test('a fixed time without a length is kept, not dropped', () {
      final d = AxiomDraft.of(
        work.copyWith(timings: const [FixedTiming(ClockRef(9, 0))]),
      );
      expect(axiomItem(d).timings, const [FixedTiming(ClockRef(9, 0))]);
    });

    test('a fixed time with a length is shown as a block', () {
      final d = AxiomDraft.of(
        work.copyWith(
          timings: const [
            FixedTiming(ClockRef(9, 0), duration: Duration(hours: 2)),
          ],
        ),
      );
      expect(d.blocks.single, (const ClockRef(9, 0), const ClockRef(11, 0)));
    });

    LogEvent off(int i, {String? period, int h = 6, EventKind? kind}) =>
        clock.stamp(
          id: 'e$i-${period ?? ''}',
          at: at(h, 0, d: 14 + i),
          ref: item('w'),
          kind: kind ?? EventKind.axiomOff,
          payload: {'periodId': ?period},
        );

    test('rows: a period is one row, by its periodId', () {
      final l = [for (var i = 0; i < 3; i++) off(i, period: 'p')];
      final rows = exceptionRows('w', EffectiveEvents(l), day);
      expect(rows, hasLength(1));
      expect(rows.single.days, 3);
      expect(rows.single.ids, hasLength(3));
    });

    test('rows: two adjacent single days stay two rows', () {
      final l = [off(0), off(1)];
      expect(exceptionRows('w', EffectiveEvents(l), day), hasLength(2));
    });

    test('rows: two adjacent periods stay two rows', () {
      final l = [off(0, period: 'a'), off(1, period: 'a'), off(2, period: 'b')];
      final rows = exceptionRows('w', EffectiveEvents(l), day);
      expect([for (final r in rows) r.days], [2, 1]);
    });

    test('the engine ignores the periodId', () {
      final ev = EffectiveEvents([off(0, period: 'a')]);
      expect(axiomExceptionOn('w', day, ev)?.kind, EventKind.axiomOff);
    });
  });

  testAxiom('LogActions.logOn stamps another day, and today as now', (
    tester,
  ) async {
    await pump(tester, at(8, 5));
    final a = LogActions(EventLog(db), fake, clock);
    final e = await tester.runAsync(
      () => a.logOn(day.addDays(3), EventKind.axiomOff, ref: item('work')),
    );
    expect(e!.mizanDay, day.addDays(3));
    final t = await tester.runAsync(
      () => a.logOn(day, EventKind.axiomOff, ref: item('work')),
    );
    expect(t!.mizanDay, day);
    expect(t.occurredAtUtc.isAtSameMomentAs(fake.now()), isTrue);
  });

  testAxiom('events logged in order on one future day keep that order', (
    tester,
  ) async {
    await pump(tester, at(8, 5));
    final a = LogActions(EventLog(db), fake, clock);
    final d = day.addDays(2);
    await tester.runAsync(() async {
      await a.logOn(d, EventKind.axiomOff, ref: item('work'));
      fake.set(at(8, 6));
      await a.logOn(
        d,
        EventKind.axiomHoursChanged,
        ref: item('work'),
        payload: {'start': '9:00', 'end': '14:00'},
      );
    });
    final ev = EffectiveEvents(await logged(tester));
    expect(axiomExceptionOn('work', d, ev)?.kind, EventKind.axiomHoursChanged);
    final rows = exceptionRows('work', ev, day);
    expect(rows.single.kind, EventKind.axiomHoursChanged);
    expect((await exceptions(tester)).every((e) => e.mizanDay == d), isTrue);
  });

  group('editor', () {
    testAxiom('creates an axiom with weekdays, buffer, breaks', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const AxiomEditor());
      await tester.enterText(
        find.descendant(
          of: find.byKey(axiomNameKey),
          matching: find.byType(EditableText),
        ),
        'Uni',
      );
      await tester.pump();
      await press(tester, find.text('Friday')); // off: Mon to Thu remain
      await clockTo(tester, const ValueKey('b0-start-clock'), 9, 0);
      await clockTo(tester, const ValueKey('b0-end-clock'), 15, 30);
      await turn(tester, bufferBeforeKey, 6); // 30 min
      await turn(tester, bufferAfterKey, 3); // 15 min
      await turn(tester, breakLengthKey(PrayerId.dhuhr), 5); // 25 min
      await press(tester, find.byKey(breakAtKey(PrayerId.dhuhr)));
      await clockTo(tester, const ValueKey('break-dhuhr-clock'), 12, 15);
      await press(tester, find.byKey(axiomSaveKey));
      expect(find.byType(AxiomEditor), findsNothing);

      final h = (await tester.runAsync(
        () => ItemRepository(db).loadAll(),
      ))!.values.singleWhere((h) => h.latest.name == 'Uni').latest;
      expect(h.kind, ItemKind.axiom);
      expect(h.repeat, const WeekdaysRepeat({1, 2, 3, 4}));
      expect(
        h.timings.single,
        const WindowTiming(ClockRef(8, 30), ClockRef(15, 45)),
      );
      expect(h.details['buffer'], {'before': 30, 'after': 15});
      expect(h.details['breakAt'], {'dhuhr': '12:15'});
      final s = (await tester.runAsync(
        () => SettingsRepository(db).prayerSettings(),
      ))!;
      expect(s.breakMinutes[PrayerId.dhuhr], 25);
      expect(s.breakMinutes[PrayerId.asr], 20);
    });

    testAxiom('a name is needed', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const AxiomEditor());
      await press(tester, find.byKey(axiomSaveKey));
      expect(find.text('Give it a name'), findsOneWidget);
      expect(find.byType(AxiomEditor), findsOneWidget);
    });

    testAxiom('editing shows the raw buffer and keeps it', (tester) async {
      final w = fixture().first.copyWith(
        timings: const [WindowTiming(ClockRef(6, 30), ClockRef(16, 0))],
        details: const {
          'buffer': {'before': 30, 'after': 0},
        },
      );
      await pump(tester, at(8, 5), items: [w, ...fixture().skip(1)]);
      await open(tester, const AxiomEditor(itemId: 'work'));
      expect(
        tester
            .widget<ClockWheels>(find.byKey(const ValueKey('b0-start-clock')))
            .hour,
        7,
      );
      await press(tester, find.byKey(axiomSaveKey));
      final h = await storedItem(tester, 'work');
      expect(
        h.timings.single,
        const WindowTiming(ClockRef(6, 30), ClockRef(16, 0)),
      );
      expect(h.details['buffer'], {'before': 30, 'after': 0});
    });

    for (final lang in ['ar']) {
      testAxiom('2x Arabic at 360x640: Save is reachable', (tester) async {
        await pump(
          tester,
          at(8, 5),
          lang: lang,
          scale: 2,
          size: const Size(360, 640),
        );
        await open(tester, const AxiomEditor());
        final f = find.byKey(axiomSaveKey);
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        expect(f.hitTestable(), findsOneWidget);
        final r = tester.getRect(f);
        final s = tester.view.physicalSize;
        expect(Rect.fromLTWH(0, 0, s.width, s.height).intersect(r), r);
        // And exceptions and the list too.
        await open(tester, const AxiomExceptions('work'));
        final p = find.byKey(periodKey);
        await tester.ensureVisible(p);
        await tester.pumpAndSettle();
        await tap(tester, p);
        final a = find.byKey(periodApplyKey);
        await tester.ensureVisible(a);
        await tester.pumpAndSettle();
        expect(a.hitTestable(), findsOneWidget);
      });
    }
  });

  group('exceptions', () {
    testAxiom('off today logs axiomOff for today, no payload', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const AxiomExceptions('work'));
      await press(tester, find.byKey(offTodayKey));
      final e = (await exceptions(tester)).single;
      expect(e.kind, EventKind.axiomOff);
      expect(e.ref, item('work'));
      expect(e.mizanDay, day);
      expect(e.payload, isEmpty);
    });

    testAxiom('different hours today logs axiomHoursChanged', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const AxiomExceptions('work'));
      await press(tester, find.byKey(hoursTodayKey));
      await clockTo(tester, exStartKey, 10, 0);
      await clockTo(tester, exEndKey, 14, 30);
      await press(tester, find.byKey(setHoursKey));
      final e = (await exceptions(tester)).single;
      expect(e.kind, EventKind.axiomHoursChanged);
      expect(e.mizanDay, day);
      expect(e.payload, {'start': '10:00', 'end': '14:30'}); // single day
    });

    testAxiom('a period logs one axiomOff a day; one row; undo period', (
      tester,
    ) async {
      await pump(tester, at(8, 5));
      await open(tester, const AxiomExceptions('work'));
      await press(tester, find.byKey(periodKey));
      await turn(tester, periodFromKey, 2); // Wed 16
      await turn(tester, periodToKey, 4); // five days
      await press(tester, find.byKey(periodApplyKey));
      var ex = await exceptions(tester);
      expect(ex, hasLength(5));
      expect(ex.every((e) => e.kind == EventKind.axiomOff), isTrue);
      expect({for (final e in ex) e.payload['periodId']}, hasLength(1));
      expect(ex.first.payload['periodId'], isNotEmpty);
      expect(
        [for (final e in ex) e.mizanDay],
        [for (var i = 2; i < 7; i++) day.addDays(i)],
      );
      // Shown again: one row.
      expect(find.text('Undo period'), findsOneWidget);
      await press(tester, find.text('Undo period'));
      expect(find.text('Undo period'), findsNothing);
      final all = await logged(tester);
      expect(all.where((e) => e.kind == EventKind.undo), hasLength(5));
      expect(exceptionRows('work', EffectiveEvents(all), day), isEmpty);
    });

    testAxiom('a double tap on Undo writes each undo once', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const AxiomExceptions('work'));
      await press(tester, find.byKey(periodKey));
      await turn(tester, periodToKey, 2);
      await press(tester, find.byKey(periodApplyKey));
      final f = find.text('Undo period');
      await show(tester, f);
      await tester.tap(f);
      await tester.tap(f);
      await settle(tester);
      final all = await logged(tester);
      expect(all.where((e) => e.kind == EventKind.undo), hasLength(3));
    });

    testAxiom('a period is at most 120 days', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const AxiomExceptions('work'));
      await press(tester, find.byKey(periodKey));
      expect(tester.widget<ClayWheel>(find.byKey(periodToKey)).count, 120);
      await turn(tester, periodToKey, 119);
      await press(tester, find.byKey(periodApplyKey));
      expect(await exceptions(tester), hasLength(120));
    });

    testAxiom('Ramadan hours: a period with other hours', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const AxiomExceptions('work'));
      await press(tester, find.byKey(periodKey));
      await press(tester, find.byKey(periodHoursKey));
      await turn(tester, periodToKey, 2);
      await clockTo(tester, exStartKey, 9, 0);
      await clockTo(tester, exEndKey, 14, 0);
      await press(tester, find.byKey(periodApplyKey));
      final ex = await exceptions(tester);
      expect(ex, hasLength(3));
      expect(ex.every((e) => e.kind == EventKind.axiomHoursChanged), isTrue);
      expect(ex.first.payload['start'], '9:00');
      expect(ex.first.payload['end'], '14:00');
      expect(ex.first.payload['periodId'], isNotEmpty);
      expect({for (final e in ex) e.payload['periodId']}, hasLength(1));
      expect(
        [for (final e in ex) e.mizanDay],
        [for (var i = 0; i < 3; i++) day.addDays(i)],
      );
    });

    testAxiom('an exception in a period wins over an earlier one today', (
      tester,
    ) async {
      await pump(tester, at(8, 5));
      await open(tester, const AxiomExceptions('work'));
      await press(tester, find.byKey(hoursTodayKey));
      await press(tester, find.byKey(setHoursKey));
      await moveTo(tester, at(8, 6));
      await press(tester, find.byKey(periodKey));
      await press(tester, find.byKey(periodApplyKey));
      final ev = EffectiveEvents(await logged(tester));
      expect(axiomExceptionOn('work', day, ev)?.kind, EventKind.axiomOff);
    });
  });

  group('entry points', () {
    testAxiom('Settings leads to My commitments, then edit and changes', (
      tester,
    ) async {
      await pump(tester, at(8, 5));
      await press(tester, find.byKey(menuKey));
      await press(tester, find.text('Settings'));
      await press(tester, find.text('My commitments'));
      expect(find.byType(AxiomList), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      await press(tester, find.byKey(commitmentChangesKey('work')));
      expect(find.byType(AxiomExceptions), findsOneWidget);
      await tap(tester, find.byType(BackMark).last);
      await press(tester, find.byKey(commitmentKey('work')));
      expect(find.byType(AxiomEditor), findsOneWidget);
      await tap(tester, find.byType(BackMark).last);
      await press(tester, find.byKey(addCommitmentKey));
      expect(find.byType(AxiomEditor), findsOneWidget);
    });

    testAxiom('a long press on the banner opens that axiom\'s changes', (
      tester,
    ) async {
      await pump(tester, at(8, 5));
      await tester.longPress(find.text('Work until 16:00'));
      await settle(tester);
      final x = tester.widget<AxiomExceptions>(find.byType(AxiomExceptions));
      expect(x.axiomId, 'work');
      expect(find.byType(StatusLine), findsNothing);
    });
  });
}
