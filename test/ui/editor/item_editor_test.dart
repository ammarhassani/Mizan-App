import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/notification_scheduler.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/design/clay/slab.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/ui/app.dart' show BackMark;
import 'package:mizan/ui/editor/item_editor.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../now/now_screen_test.dart' hide main;

/// The scheduler, counting its permission asks; grants or denies. Like the
/// real one, an ask marks notifications as asked.
class Asker implements NotificationScheduler {
  Asker({this.grant = true});
  final bool grant;
  var asks = 0;

  @override
  Future<bool> ensurePermission() async {
    asks++;
    await SettingsRepository(db).setNotificationsAsked();
    return grant;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

final allKept = PrayerId.values.toSet();

EditorDraft blank(ItemKind kind, {Set<PrayerId>? kept}) =>
    EditorDraft.blank(kind, id: 'x', startDate: day, kept: kept ?? allKept)
      ..name = 'Thing';

EditorDraft preset(String id, {String lang = 'en'}) => EditorDraft.preset(
  content.presets,
  id,
  id: 'p',
  startDate: day,
  lang: lang,
);

Item worship(Timing t, {Set<String> tags = const {}}) => Item(
  id: 'w',
  kind: ItemKind.habit,
  name: 'Wird',
  timings: [t],
  repeat: const DailyRepeat(),
  startDate: from,
  habitClass: HabitClass.worshipVoluntary,
  tags: tags,
);

AnchorOffsetRef on(AnchorRef a, [int minutes = 0]) =>
    AnchorOffsetRef(a, Duration(minutes: minutes));

Finder slabWith(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(Slab));
bool sunk(WidgetTester tester, String text) =>
    tester.widget<Slab>(slabWith(text)).sunk ?? false;

Future<Map<String, ItemHistory>> stored(WidgetTester tester) async =>
    (await tester.runAsync(() => ItemRepository(db).loadAll()))!;

/// The editor over Now, as the "+" mark or a later screen opens it.
Future<void> openEditor(
  WidgetTester tester, {
  ItemKind? kind,
  String? itemId,
}) async {
  unawaited(
    showItemEditor(
      tester.element(find.byType(NowScreen)),
      kind: kind,
      itemId: itemId,
    ),
  );
  await settle(tester);
  expect(find.byType(ItemEditor), findsOneWidget);
}

/// [k] scrolled to, on screen, then tapped.
Future<void> press(WidgetTester tester, Key k) async {
  final f = find.byKey(k);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  expect(f.hitTestable(), findsOneWidget, reason: '$k is not reachable');
  await tap(tester, f);
}

Future<void> next(WidgetTester tester) => press(tester, editorNextKey);

/// The back mark, scrolled to: a step back.
Future<void> back(WidgetTester tester) async {
  final f = find.byType(BackMark);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tap(tester, f);
}

/// [testNow], unmounting the app even when the test fails: a mounted app
/// holds the database open and the run would hang.
void testEditor(String description, Future<void> Function(WidgetTester) body) =>
    testWidgets(description, (tester) async {
      try {
        await body(tester);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }
    });
Future<void> save(WidgetTester tester) => press(tester, editorSaveKey);

Future<void> typeName(WidgetTester tester, String name) async {
  await tester.enterText(
    find.descendant(
      of: find.byKey(nameFieldKey),
      matching: find.byType(EditableText),
    ),
    name,
  );
  await tester.pump();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tap(tester, f);
}

/// Next until the Save step.
Future<void> toSave(WidgetTester tester) async {
  while (find.byKey(editorSaveKey).evaluate().isEmpty) {
    await next(tester);
  }
}

/// Items with nothing that needs notifications: no critical dose, no timed
/// task with a reminder.
List<Item> quiet() => [
  for (final i in fixture())
    if (!(i.critical || (i.kind == ItemKind.task && i.reminderLead != null))) i,
];

void main() {
  setUpAll(loadContentAndFonts);

  group('buildItem', () {
    final modes = <String, List<Timing>?>{
      'anytime': null,
      'fixed': const [FixedTiming(ClockRef(8, 0))],
      'fixed with a duration': const [
        FixedTiming(ClockRef(16, 0), duration: Duration(minutes: 45)),
      ],
      'fixed at an anchor': [FixedTiming(on(const SunriseAnchor(), 15))],
      'window of clocks': const [WindowTiming(ClockRef(8, 0), ClockRef(11, 0))],
      'window of anchors': [
        WindowTiming(
          on(const SunriseAnchor(), 15),
          on(const PrayerStartAnchor(PrayerId.dhuhr), -10),
        ),
      ],
      'window from an axiom': [
        WindowTiming(on(const AxiomEndAnchor('work')), const ClockRef(18, 0)),
      ],
      'after an event': const [
        AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
      ],
      'after an event with a deadline': [
        AfterEventTiming(
          const AxiomEndAnchor('work'),
          deadline: on(const PrayerStartAnchor(PrayerId.maghrib)),
        ),
      ],
      'after another item': const [AfterEventTiming(ItemDoneAnchor('gym'))],
      'two times': const [
        FixedTiming(ClockRef(8, 0)),
        FixedTiming(ClockRef(20, 0)),
      ],
    };
    for (final kind in [ItemKind.intake, ItemKind.habit, ItemKind.task]) {
      for (final MapEntry(key: mode, value: timings) in modes.entries) {
        test('${kind.name}, $mode: a valid item', () {
          final d = blank(kind);
          if (timings == null) {
            d.timed = false;
          } else {
            d
              ..timed = true
              ..timings = [...timings];
          }
          final item = buildItem(d);
          expect(item.validate(), isEmpty);
          expect(item.kind, kind);
          expect(item.name, 'Thing');
          expect(
            item.timings,
            timings ?? const [AnytimeTiming(AnytimePeriod.day)],
          );
        });
      }
    }

    test('anytime is always the only timing', () {
      final d = blank(ItemKind.intake)
        ..timed = true
        ..timings = [const FixedTiming(ClockRef(8, 0))]
        ..timed = false
        ..period = AnytimePeriod.week;
      expect(buildItem(d).timings, const [AnytimeTiming(AnytimePeriod.week)]);
    });

    test('a new intake or task has no time and is due any time today; a '
        'habit is after a kept prayer', () {
      for (final k in [ItemKind.intake, ItemKind.task]) {
        final d = blank(k);
        expect(d.timed, isFalse);
        expect(d.period, AnytimePeriod.day);
        expect(buildItem(d).timings, const [AnytimeTiming(AnytimePeriod.day)]);
      }
      final h = blank(ItemKind.habit, kept: {PrayerId.asr, PrayerId.isha});
      expect(buildItem(h).timings, const [
        AfterEventTiming(PrayerStartAnchor(PrayerId.asr)),
      ]);
      expect(buildItem(blank(ItemKind.habit, kept: {})).timings, const [
        AnytimeTiming(AnytimePeriod.day),
      ]);
      // A timed task reminds an hour ahead by default; untimed, never.
      final t = blank(ItemKind.task);
      expect(buildItem(t).reminderLead, isNull);
      t
        ..timed = true
        ..timings = [const FixedTiming(ClockRef(16, 0))];
      expect(buildItem(t).reminderLead, const Duration(hours: 1));
    });

    test('kind-only fields stay with their kind', () {
      Item as(ItemKind k) => buildItem(
        blank(k)
          ..critical = true
          ..showNameOnLockScreen = true
          ..habitClass = HabitClass.worshipVoluntary
          ..deadline = day.addDays(3)
          ..notes = ' Bring the card '
          ..location = 'Clinic',
      );
      final intake = as(ItemKind.intake);
      expect(intake.critical, isTrue);
      expect(intake.showNameOnLockScreen, isTrue);
      expect(intake.habitClass, isNull);
      expect(intake.deadline, isNull);
      final habit = as(ItemKind.habit);
      expect(habit.critical, isFalse);
      expect(habit.showNameOnLockScreen, isFalse);
      expect(habit.habitClass, HabitClass.worshipVoluntary);
      final task = as(ItemKind.task);
      expect(task.critical, isFalse);
      expect(task.habitClass, isNull);
      expect(task.deadline, day.addDays(3));
      expect(task.details['notes'], 'Bring the card');
      expect(task.details['location'], 'Clinic');
      for (final i in [intake, habit, task]) {
        expect(i.validate(), isEmpty);
      }
    });

    test('the night wird toggle tags worship habits only (Muslim 747)', () {
      final w = blank(ItemKind.habit)
        ..habitClass = HabitClass.worshipVoluntary
        ..night = true;
      expect(buildItem(w).tags, contains(kTagNight));
      w.night = false;
      expect(buildItem(w).tags, isNot(contains(kTagNight)));
      final life = blank(ItemKind.habit)
        ..habitClass = HabitClass.life
        ..night = true;
      expect(buildItem(life).tags, isNot(contains(kTagNight)));
      // Qiyam comes tagged night; the toggle starts on.
      expect(preset('qiyam').night, isTrue);
      expect(buildItem(preset('qiyam')).tags, contains(kTagNight));
    });

    test('once happens on its start day', () {
      final d = blank(ItemKind.task)
        ..repeat = OnceRepeat(day)
        ..startDate = day.addDays(5)
        ..endDate = day.addDays(9);
      final i = buildItem(d);
      expect(i.repeat, OnceRepeat(day.addDays(5)));
      expect(i.endDate, isNull);
      expect(i.validate(), isEmpty);
    });

    test('validation messages read as words, never the engine\'s', () {
      final l = lookupAppLocalizations(const Locale('en'));
      final d = blank(ItemKind.intake)..amountType = AmountType.measure;
      final errors = buildItem(d).validate();
      expect(errors, ['measure needs a unit']);
      expect(problemText(l, errors.single), 'An amount needs a unit');
      d
        ..unit = 'ml'
        ..repeat = const WeekdaysRepeat({});
      expect(
        [for (final e in buildItem(d).validate()) problemText(l, e)],
        ['Choose at least one day'],
      );
      expect(problemText(l, 'something new'), 'This can\'t be saved yet');
      final ar = lookupAppLocalizations(const Locale('ar'));
      expect(problemText(ar, 'measure needs a unit'), isNot(contains('unit')));
    });
  });

  group('presets', () {
    test('a medicine defaults to critical, a supplement does not; neither '
        'shows its name on the lock screen', () {
      for (final id in ['medicine', 'inhaler', 'medicine_drops']) {
        final i = buildItem(preset(id));
        expect(i.critical, isTrue, reason: id);
        expect(i.showNameOnLockScreen, isFalse, reason: id);
      }
      for (final id in ['vitamin_d', 'creatine', 'water', 'magnesium']) {
        expect(buildItem(preset(id)).critical, isFalse, reason: id);
      }
    });

    test('named in the user\'s language, not toItem\'s English', () {
      expect(preset('medicine', lang: 'ar').name, 'دواء');
      expect(preset('medicine').name, 'Medicine');
      expect(preset('quran_wird', lang: 'ar').name, 'ورد القرآن');
    });

    test('every preset builds a valid item that remembers its preset', () {
      final p = content.presets;
      for (final id in [
        for (final x in p.intake) x.id,
        for (final x in p.habits) x.id,
        for (final x in p.tasks) x.id,
      ]) {
        final i = buildItem(preset(id));
        expect(i.validate(), isEmpty, reason: id);
        expect(i.details['presetId'], id);
      }
    });

    test('a floor with its own plan rebuilds through toItem(floor:)', () {
      final p = content.presets;
      final adhkar = preset('adhkar_morning')..setFloor(p, 5);
      expect(adhkar.floor, 5);
      expect(
        buildItem(adhkar).repeat,
        const TimesPerRepeat(5, RepeatPeriod.week),
      );
      final rawatib = preset('rawatib')..setFloor(p, 6);
      expect(
        buildItem(rawatib).timings,
        p.toItem('rawatib', id: 'p', startDate: day, floor: 6).timings,
      );
      expect(buildItem(rawatib).target, 6);
    });

    test('a floor with no plan of its own sets the amount and keeps the '
        'user\'s timing', () {
      final d = preset('quran_wird')
        ..timings = [const AfterEventTiming(PrayerStartAnchor(PrayerId.isha))]
        ..setFloor(content.presets, 2);
      final i = buildItem(d);
      expect(i.target, 2);
      expect(i.timings, const [
        AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
      ]);
    });

    test('an item from a preset reopens on its preset and floor', () {
      final p = content.presets;
      for (final (id, floor) in [
        ('gym_visits', 2.0),
        ('quran_wird', 10.0),
        ('adhkar_evening', 7.0),
      ]) {
        final saved = buildItem(preset(id)..setFloor(p, floor));
        final again = EditorDraft.of(saved, presets: p);
        expect(again.presetId, id);
        expect(again.floor, floor, reason: id);
        expect(buildItem(again), saved);
      }
    });
  });

  group('disliked times', () {
    test('a worship habit at a disliked time is noted, with the nearest '
        'allowed time', () {
      final hit = dislikedAt(
        worship(const FixedTiming(ClockRef(15, 30))),
        clock,
        day,
      )!;
      expect(hit.index, 0);
      // Asr 14:47 to Maghrib 17:06: just before Asr is nearer.
      expect((hit.nearest.hour, hit.nearest.minute), (14, 46));
      final late = dislikedAt(
        worship(const FixedTiming(ClockRef(16, 50))),
        clock,
        day,
      )!;
      expect((late.nearest.hour, late.nearest.minute), (17, 6));
      // A window's start counts, an anchor's too.
      expect(
        dislikedAt(
          worship(
            WindowTiming(
              on(const PrayerStartAnchor(PrayerId.asr)),
              on(const PrayerStartAnchor(PrayerId.maghrib)),
            ),
          ),
          clock,
          day,
        ),
        isNotNull,
      );
    });

    test('the Fajr Sunnah is exempt between Fajr and sunrise only', () {
      Item fajr(int h, int m) => worship(
        FixedTiming(ClockRef(h, m)),
        tags: {kTagFajrSunnah, kTagPrayer},
      );
      expect(dislikedAt(fajr(5, 30), clock, day), isNull);
      // Sunrise 06:29: until the sun is a spear's length up, not exempt.
      expect(dislikedAt(fajr(6, 40), clock, day), isNotNull);
      expect(
        dislikedAt(worship(const FixedTiming(ClockRef(5, 30))), clock, day),
        isNotNull,
      );
    });

    test('life habits, after-event timings and allowed times are never '
        'noted', () {
      final at1530 = worship(const FixedTiming(ClockRef(15, 30)));
      expect(
        dislikedAt(
          Item.fromJson({
            ...at1530.toJson(),
            'habitClass': HabitClass.life.name,
          }),
          clock,
          day,
        ),
        isNull,
      );
      expect(
        dislikedAt(
          worship(const AfterEventTiming(PrayerStartAnchor(PrayerId.asr))),
          clock,
          day,
        ),
        isNull,
      );
      expect(
        dislikedAt(worship(const FixedTiming(ClockRef(21, 0))), clock, day),
        isNull,
      );
      expect(
        dislikedAt(buildItem(preset('duha')), clock, day),
        isNull,
        reason: 'Duha runs sunrise+30 to Dhuhr-30',
      );
    });
  });

  group('the editor', () {
    testEditor('"+" on Now opens it; anytime cannot take a second time', (
      tester,
    ) async {
      await pump(tester, at(8, 5));
      await tap(tester, find.byKey(addKey));
      expect(find.byType(ItemEditor), findsOneWidget);
      await tap(tester, find.byKey(kindKey(ItemKind.intake)));
      await next(tester);
      await typeName(tester, 'Dates');
      await next(tester);
      expect(find.text('Does this have a time?'), findsOneWidget);
      expect(sunk(tester, 'No, any time'), isTrue);
      await next(tester);
      expect(sunk(tester, 'Any time today'), isTrue);
      expect(find.byKey(addTimingKey), findsNothing);
      // With a time, another may be added.
      await back(tester);
      await tap(tester, find.text('Yes, it has a time'));
      await next(tester);
      expect(find.byKey(addTimingKey), findsOneWidget);
      // Back to anytime: the times go, and with them the way to add one.
      await back(tester);
      await tap(tester, find.text('No, any time'));
      await next(tester);
      expect(find.byKey(addTimingKey), findsNothing);
      await toSave(tester);
      await save(tester);
      expect(find.byType(ItemEditor), findsNothing);
      final dates = (await stored(
        tester,
      )).values.singleWhere((h) => h.latest.name == 'Dates').latest;
      expect(dates.timings, const [AnytimeTiming(AnytimePeriod.day)]);
      expect(dates.kind, ItemKind.intake);
    });

    testEditor('a medicine preset starts Critical, its name off the lock '
        'screen; a supplement does not', (tester) async {
      await pump(tester, at(8, 5), items: quiet());
      await openEditor(tester, kind: ItemKind.intake);
      await tapText(tester, 'Medicine');
      await toSave(tester);
      expect(sunk(tester, 'Critical'), isTrue);
      expect(sunk(tester, 'Show the name on the lock screen'), isFalse);
      await back(tester);
      await back(tester);
      await back(tester);
      await back(tester);
      await tapText(tester, 'Vitamin D');
      await toSave(tester);
      expect(sunk(tester, 'Critical'), isFalse);
      expect(find.text('Show the name on the lock screen'), findsNothing);
    });

    testEditor('a validation problem shows in words and nothing is saved', (
      tester,
    ) async {
      await pump(tester, at(8, 5));
      await openEditor(tester, kind: ItemKind.intake);
      await typeName(tester, 'Juice');
      await toSave(tester);
      await tap(tester, find.text('An amount'));
      await save(tester);
      expect(find.text('An amount needs a unit'), findsOneWidget);
      expect(find.byType(ItemEditor), findsOneWidget);
      expect(
        (await stored(tester)).values.where((h) => h.latest.name == 'Juice'),
        isEmpty,
      );
    });

    group('permission on first need', () {
      testEditor('the first critical intake asks once; the next does not', (
        tester,
      ) async {
        final asker = Asker();
        await pump(
          tester,
          at(8, 5),
          items: quiet(),
          extra: [notificationSchedulerProvider.overrideWithValue(asker)],
        );
        await openEditor(tester, kind: ItemKind.intake);
        await tapText(tester, 'Medicine');
        await toSave(tester);
        await save(tester);
        expect(asker.asks, 1);
        expect(find.byType(ItemEditor), findsNothing);
        await openEditor(tester, kind: ItemKind.intake);
        await tapText(tester, 'Inhaler');
        await toSave(tester);
        await save(tester);
        expect(asker.asks, 1);
        expect(
          (await stored(tester)).values.where((h) => h.latest.critical),
          hasLength(2),
        );
      });

      testEditor('first need is the asked flag, not the items: never asked, '
          'a critical intake asks even with one already there', (tester) async {
        final asker = Asker();
        await pump(
          tester,
          at(8, 5),
          extra: [notificationSchedulerProvider.overrideWithValue(asker)],
        );
        await openEditor(tester, kind: ItemKind.intake);
        await tapText(tester, 'Medicine');
        await toSave(tester);
        await save(tester);
        expect(asker.asks, 1);
      });

      testEditor('asked before (onboarding, adhan): a first critical intake '
          'does not ask again', (tester) async {
        final asker = Asker();
        await pump(
          tester,
          at(8, 5),
          items: quiet(),
          extra: [notificationSchedulerProvider.overrideWithValue(asker)],
        );
        await tester.runAsync(SettingsRepository(db).setNotificationsAsked);
        await openEditor(tester, kind: ItemKind.intake);
        await tapText(tester, 'Medicine');
        await toSave(tester);
        await save(tester);
        expect(asker.asks, 0);
        expect(find.byType(ItemEditor), findsNothing);
      });

      testEditor('the first timed task with a reminder asks', (tester) async {
        final asker = Asker();
        await pump(
          tester,
          at(8, 5),
          items: quiet(),
          extra: [notificationSchedulerProvider.overrideWithValue(asker)],
        );
        await openEditor(tester, kind: ItemKind.task);
        await tapText(tester, 'Doctor appointment');
        expect(sunk(tester, 'Yes, it has a time'), isTrue);
        await toSave(tester);
        expect(sunk(tester, '1 hour before'), isTrue);
        await save(tester);
        expect(asker.asks, 1);
      });

      testEditor('a non-critical anytime intake never asks', (tester) async {
        final asker = Asker();
        await pump(
          tester,
          at(8, 5),
          items: quiet(),
          extra: [notificationSchedulerProvider.overrideWithValue(asker)],
        );
        await openEditor(tester, kind: ItemKind.intake);
        await tapText(tester, 'Water');
        await toSave(tester);
        await save(tester);
        expect(asker.asks, 0);
        expect(
          (await stored(tester)).values.where((h) => h.latest.name == 'Water'),
          hasLength(2), // the fixture's and this one
        );
      });

      testEditor('denied, the item is still saved, with one quiet line', (
        tester,
      ) async {
        final asker = Asker(grant: false);
        await pump(
          tester,
          at(8, 5),
          items: quiet(),
          extra: [notificationSchedulerProvider.overrideWithValue(asker)],
        );
        await openEditor(tester, kind: ItemKind.intake);
        await tapText(tester, 'Medicine');
        await toSave(tester);
        await save(tester);
        expect(asker.asks, 1);
        expect(
          (await stored(tester)).values.where((h) => h.latest.critical),
          hasLength(1),
        );
        expect(find.byKey(remindersOffKey), findsOneWidget);
        expect(find.textContaining('Saved. Reminders are off'), findsOneWidget);
        expect(badCopy(textOf(tester, remindersOffKey)), isFalse);
        await press(tester, editorDoneKey);
        expect(find.byType(ItemEditor), findsNothing);
      });
    });

    group('make this a habit', () {
      final weekly = makeItem(
        'call',
        'Call my parents',
        ItemKind.task,
        anytimeDay,
        repeat: const WeekdaysRepeat({5}),
      );

      for (final id in ['creatine', 'call']) {
        testEditor('$id becomes a habit: a new revision, same id and history', (
          tester,
        ) async {
          await pump(tester, at(8, 5), items: [...fixture(), weekly]);
          final before = (await stored(tester))[id]!;
          await openEditor(tester, itemId: id);
          await toSave(tester);
          await press(tester, makeHabitKey);
          await save(tester);
          final after = (await stored(tester))[id]!;
          expect(after.revisions, hasLength(2));
          expect(after.revisions.first.item, before.latest);
          expect(after.latest.kind, ItemKind.habit);
          expect(after.latest.habitClass, HabitClass.life);
          expect(after.latest.name, before.latest.name);
          expect(after.latest.timings, before.latest.timings);
        });
      }

      testEditor('not offered on a one-off task or a new item', (tester) async {
        await pump(tester, at(8, 5));
        await openEditor(tester, itemId: 'passport');
        await toSave(tester);
        expect(find.byKey(makeHabitKey), findsNothing);
        await back(tester);
        await back(tester);
        await back(tester);
        await back(tester);
        await back(tester);
        await openEditor(tester, kind: ItemKind.intake);
        await typeName(tester, 'Tea');
        await toSave(tester);
        expect(find.byKey(makeHabitKey), findsNothing);
      });
    });

    testEditor('a new habit suggests "After" only the prayers the user keeps, '
        'plus commitments and other items', (tester) async {
      await pump(tester, at(8, 5));
      await tester.runAsync(
        () => SettingsRepository(
          db,
        ).saveKeptPrayers({PrayerId.fajr, PrayerId.isha}),
      );
      await settle(tester);
      await openEditor(tester, kind: ItemKind.habit);
      await typeName(tester, 'Walk');
      await next(tester);
      expect(sunk(tester, 'Yes, it has a time'), isTrue);
      await next(tester);
      expect(sunk(tester, 'After an event'), isTrue);
      expect(sunk(tester, 'After Fajr'), isTrue);
      expect(find.text('After Isha'), findsOneWidget);
      for (final p in ['Dhuhr', 'Asr', 'Maghrib']) {
        expect(find.text('After $p'), findsNothing, reason: p);
      }
      expect(find.text('After Work ends'), findsOneWidget);
      expect(find.text('After Work starts'), findsOneWidget);
      expect(find.text('After Gym is done'), findsOneWidget);
      expect(find.text('After sunrise'), findsOneWidget);
      await tapText(tester, 'After Work ends');
      await toSave(tester);
      await save(tester);
      final walk = (await stored(
        tester,
      )).values.singleWhere((h) => h.latest.name == 'Walk').latest;
      expect(walk.timings, const [AfterEventTiming(AxiomEndAnchor('work'))]);
      expect(walk.habitClass, HabitClass.life);
    });

    group('disliked times', () {
      final wird = worship(
        const FixedTiming(ClockRef(15, 30)),
      ).copyWith(id: 'wird', name: 'Wird');
      const note = 'This time is one in which voluntary prayer is disliked';

      testEditor('one note and the nearest allowed time; saving is never '
          'blocked', (tester) async {
        await pump(tester, at(8, 5), items: [...fixture(), wird]);
        await openEditor(tester, itemId: 'wird');
        await next(tester);
        await next(tester);
        expect(find.text(note), findsOneWidget);
        expect(find.text('Use 14:46 instead'), findsOneWidget);
        await toSave(tester);
        // The note follows to the last page, where the class is chosen.
        expect(find.text(note), findsOneWidget);
        await save(tester);
        expect(find.byType(ItemEditor), findsNothing);
        expect((await stored(tester))['wird']!.revisions, hasLength(2));
      });

      testEditor('the nearest allowed time, taken, clears the note', (
        tester,
      ) async {
        await pump(tester, at(8, 5), items: [...fixture(), wird]);
        await openEditor(tester, itemId: 'wird');
        await next(tester);
        await next(tester);
        await tapText(tester, 'Use 14:46 instead');
        expect(find.text(note), findsNothing);
        await toSave(tester);
        await save(tester);
        expect((await stored(tester))['wird']!.latest.timings, const [
          FixedTiming(ClockRef(14, 46)),
        ]);
      });

      testEditor('a life habit at the same time has no note', (tester) async {
        final gym = wird.copyWith(habitClass: HabitClass.life);
        await pump(tester, at(8, 5), items: [...fixture(), gym]);
        await openEditor(tester, itemId: 'wird');
        await next(tester);
        await next(tester);
        expect(find.text(note), findsNothing);
      });
    });

    // Review Focus 5: Arabic, 2x text, a 360x640 phone.
    for (final kind in [ItemKind.intake, ItemKind.habit, ItemKind.task]) {
      testEditor('2x Arabic at 360x640: Next and Save are reachable on every '
          'step (${kind.name})', (tester) async {
        await pump(
          tester,
          at(8, 5),
          lang: 'ar',
          scale: 2,
          size: const Size(360, 640),
          items: quiet(),
          extra: [notificationSchedulerProvider.overrideWithValue(Asker())],
        );
        await press(tester, addKey);
        await press(tester, kindKey(kind));
        await next(tester);
        await typeName(tester, 'شيء');
        var steps = 1;
        while (find.byKey(editorSaveKey).evaluate().isEmpty) {
          await next(tester);
          steps++;
        }
        expect(steps, 5, reason: 'name, time?, timing, repeat, details');
        // With a time too: the timing page with its clock wheels.
        for (var i = 0; i < 3; i++) {
          await back(tester);
        }
        await press(tester, hasTimeKey(true));
        await next(tester);
        await next(tester);
        await next(tester);
        await save(tester);
        expect(find.byType(ItemEditor), findsNothing);
        final saved = (await stored(
          tester,
        )).values.singleWhere((h) => h.latest.name == 'شيء').latest;
        expect(saved.kind, kind);
        expect(saved.timings.single, isNot(isA<AnytimeTiming>()));
      });
    }
  });
}
