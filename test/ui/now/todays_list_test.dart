import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/now_controller.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/design/clay/edges.dart';
import 'package:mizan/design/clay/marks.dart';
import 'package:mizan/design/clay/slab.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';

import 'now_screen_test.dart' hide main;

/// The fixture plus a walk (an anytime habit) and three errands.
List<Item> listItems({bool iron = false}) => [
  ...fixture(),
  makeItem('walk', 'Walk', ItemKind.habit, anytimeDay),
  for (final (id, name) in [
    ('bank', 'Bank errand'),
    ('gift', 'Buy a gift'),
    ('car', 'Wash the car'),
  ])
    makeItem(id, name, ItemKind.task, anytimeDay),
  if (iron)
    makeItem(
      'iron',
      'Iron',
      ItemKind.intake,
      anytimeDay,
    ).copyWith(critical: true),
];

/// 08:05 at work, the dose taken: six on the list, four done. Creatine,
/// Water and Vitamin D (held by Work since 07:00); the walk; the passport
/// and the bank (both picked).
List<LogEvent> listDay() => [
  ...seed(),
  took('metformin', 0, at(8, 1)),
  ev(at(6, 1), item('bank'), EventKind.taskPicked),
  for (final (id, h, m) in [
    ('walk', 7, 0),
    ('creatine', 7, 30),
    ('bank', 7, 45),
    ('vitamin_d', 8, 2),
  ])
    ev(at(h, m), item(id), EventKind.done, key: key(item(id))),
];

Finder inMoment(Finder f) =>
    find.descendant(of: find.byKey(momentKey), matching: f);

/// Writes that fail once, then work.
class FlakyLog extends LogActions {
  FlakyLog(super.log, super.clock, super.day);
  var fail = true;

  @override
  Future<LogEvent> log(
    EventKind kind, {
    required ItemRef ref,
    String? occurrenceKey,
    double? amount,
    Map<String, Object?> payload = const {},
  }) {
    if (fail) {
      fail = false;
      throw StateError('disk full');
    }
    return super.log(
      kind,
      ref: ref,
      occurrenceKey: occurrenceKey,
      amount: amount,
      payload: payload,
    );
  }
}

Finder inList(Finder f) =>
    find.descendant(of: find.byType(Recess), matching: f);

Finder ticks() =>
    find.byWidgetPredicate((w) => w is Mark && w.glyph == Glyph.tick);

void main() {
  setUpAll(loadContentAndFonts);

  testNow('collapsed: "2 of 6 left" and what is left; open: Intake, Habits '
      'and Tasks in a recess with a shurafat edge', (tester) async {
    await pump(tester, at(8, 5), items: listItems(), events: listDay());
    expect(find.text("Today's list"), findsOneWidget);
    expect(find.text('2 of 6 left'), findsOneWidget);
    // What is left, by name; nothing done, no sections yet.
    expect(inList(find.text('Water')), findsOneWidget);
    expect(inList(find.text('Renew passport')), findsOneWidget);
    expect(find.text('Creatine'), findsNothing);
    expect(find.text('Intake'), findsNothing);
    // The list is on the wall: the line under the band does not repeat it.
    expect(find.byKey(listLineKey), findsNothing);
    expect(textOf(tester, nextKey), 'Then: Dhuhr at 11:48');

    await tap(tester, find.text('Open the list'));
    expect(
      find.descendant(
        of: find.byType(Recess),
        matching: find.byType(ShurafatEdge),
      ),
      findsOneWidget,
    );
    final order = [
      'Intake',
      'Creatine',
      'Vitamin D',
      'Water',
      'Habits',
      'Walk',
      'Tasks',
      'Renew passport',
      'Bank errand',
    ];
    final ys = [
      for (final s in order) tester.getTopLeft(inList(find.text(s))).dy,
    ];
    expect(ys, [...ys]..sort(), reason: '$order');
    // Done rows carry the carved tick: Creatine, Vitamin D, Walk, Bank.
    expect(inList(ticks()), findsNWidgets(4));

    // Open, the list outgrows the phone: its footer is scrolled to.
    await tester.ensureVisible(find.text('Show less'));
    await tap(tester, find.text('Show less'));
    expect(find.text('Intake'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testNow('every row tells screen readers whether it is done (I7)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, at(8, 5), items: listItems(), events: listDay());
    // Collapsed: what is left, none done.
    expect(
      tester.getSemantics(inList(find.text('Water'))),
      isSemantics(hasCheckedState: true, isChecked: false),
    );
    await tap(tester, find.text('Open the list'));
    for (final (name, done) in [
      ('Creatine', true), // done: no tap left
      ('Walk', true),
      ('Renew passport', false), // ticked by a tap
      ('Water', false), // an amount: no tick of its own
    ]) {
      expect(
        tester.getSemantics(inList(find.text(name))),
        isSemantics(hasCheckedState: true, isChecked: done),
        reason: name,
      );
    }
    handle.dispose();
  });

  testNow('a plain row is ticked by a tap; the panel never swipes', (
    tester,
  ) async {
    await pump(tester, at(8, 5), items: listItems(), events: listDay());
    final before = (await logged(tester)).length;
    await fling(tester, find.byKey(cardKey));
    expect(await logged(tester), hasLength(before));

    await tap(tester, find.text('Open the list'));
    await tap(tester, inList(find.text('Renew passport')));
    final e = await last(tester);
    expect(
      (e.kind, e.ref, e.occurrenceKey),
      (EventKind.done, item('passport'), key(item('passport'))),
    );
    expect(find.text('1 of 6 left'), findsOneWidget);
  });

  group('measure items', () {
    List<LogEvent> water(double l) => [
      ...listDay(),
      ev(
        at(7, 40),
        item('water'),
        EventKind.amountAdded,
        key: key(item('water')),
        amount: l,
      ),
    ];

    testNow('"1.25 of 3 L" with +250 ml and +500 ml; a quick-add logs '
        'amountAdded', (tester) async {
      await pump(tester, at(8, 5), items: listItems(), events: water(1.25));
      await tap(tester, find.text('Open the list'));
      expect(inList(find.text('1.25 of 3 L')), findsOneWidget);
      expect(find.widgetWithText(Slab, '+250 ml'), findsOneWidget);
      expect(find.widgetWithText(Slab, '+500 ml'), findsOneWidget);

      await tap(tester, find.text('+250 ml'));
      final e = await last(tester);
      expect(
        (e.kind, e.ref, e.occurrenceKey, e.amount),
        (EventKind.amountAdded, item('water'), key(item('water')), 0.25),
      );
      expect(inList(find.text('1.5 of 3 L')), findsOneWidget);
    });

    testNow('at the target the row shows done', (tester) async {
      await pump(tester, at(8, 5), items: listItems(), events: water(2.75));
      await tap(tester, find.text('Open the list'));
      expect(inList(ticks()), findsNWidgets(4));
      await tap(tester, find.text('+250 ml'));
      expect(inList(find.text('3 of 3 L')), findsOneWidget);
      expect(find.text('+250 ml'), findsNothing);
      expect(inList(ticks()), findsNWidgets(5));
      expect(find.text('1 of 6 left'), findsOneWidget);
    });

    testNow('Arabic digits and the Arabic decimal mark', (tester) async {
      await pump(
        tester,
        at(8, 5),
        items: listItems(),
        events: water(1.25),
        lang: 'ar',
        arabicDigits: true,
      );
      expect(find.text('بقي ٢ من ٦'), findsOneWidget);
      await tap(tester, find.text('افتح القائمة'));
      expect(inList(find.textContaining('١٫٢٥ من ٣ ')), findsOneWidget);
      expect(find.widgetWithText(Slab, '‏+٢٥٠ مل'), findsOneWidget);
    });
  });

  group('a quick-add that reaches the target is a completion (R15)', () {
    testNow('water: a tick; short of the target, no moment', (tester) async {
      for (final (l, moment) in [(1.25, false), (2.75, true)]) {
        await pump(
          tester,
          at(8, 5),
          items: listItems(),
          events: [
            ...listDay(),
            ev(
              at(7, 40),
              item('water'),
              EventKind.amountAdded,
              key: key(item('water')),
              amount: l,
            ),
          ],
        );
        await tap(tester, find.text('Open the list'));
        await tester.tap(find.text('+250 ml'));
        await land(tester);
        expect(
          inMoment(ticks()),
          moment ? findsOneWidget : findsNothing,
          reason: '$l L',
        );
        expect(find.byKey(momentKey), moment ? findsOneWidget : findsNothing);
        await settle(tester);
      }
    });

    testNow('an amount habit: Alhamdulillah and its fact', (tester) async {
      final pages =
          makeItem(
            'pages',
            'Quran pages',
            ItemKind.habit,
            anytimeDay,
            habitClass: HabitClass.worshipVoluntary,
          ).copyWith(
            amountType: AmountType.measure,
            unit: 'pages',
            target: 10,
            quickAdds: const [2, 5],
          );
      await pump(
        tester,
        at(8, 5),
        items: [...listItems(), pages],
        events: [
          ...listDay(),
          ev(
            at(7, 50),
            item('pages'),
            EventKind.amountAdded,
            key: key(item('pages')),
            amount: 8,
          ),
        ],
      );
      await tap(tester, find.text('Open the list'));
      expect(inList(find.text('8 of 10 pages')), findsOneWidget);
      await tester.tap(find.text('+2 pages'));
      await land(tester);
      expect(inMoment(find.text('Alhamdulillah')), findsOneWidget);
      expect(
        inMoment(
          find.text(
            content.copy.facts['countSinceMonth']!['en']!.replaceAll(
              '{n}',
              '1',
            ),
          ),
        ),
        findsOneWidget,
      );
    });
  });

  group('an anytime critical intake', () {
    testNow('shows Taken / Skipped / Not sure, never a one-tap tick; '
        'Taken ticks it, with no reward', (tester) async {
      await pump(
        tester,
        at(8, 5),
        items: listItems(iron: true),
        events: listDay(),
      );
      expect(find.text('3 of 7 left'), findsOneWidget);
      await tap(tester, find.text('Open the list'));
      for (final a in ['Taken', 'Skipped', 'Not sure']) {
        expect(inList(find.widgetWithText(Slab, a)), findsOneWidget);
      }
      // The name is not a tick.
      final before = (await logged(tester)).length;
      await tap(tester, inList(find.text('Iron')));
      expect(await logged(tester), hasLength(before));

      await tester.tap(find.widgetWithText(Slab, 'Taken'));
      await land(tester);
      expect(find.byKey(momentKey), findsNothing); // no game element
      await settle(tester);
      final e = await last(tester);
      expect(
        (e.kind, e.ref, e.occurrenceKey),
        (EventKind.taken, item('iron'), key(item('iron'))),
      );
      expect(find.widgetWithText(Slab, 'Taken'), findsNothing);
      expect(inList(ticks()), findsNWidgets(5));
      expect(find.byKey(factKey), findsNothing);
    });

    for (final (label, kind) in [
      ('Skipped', EventKind.doseSkipped),
      ('Not sure', EventKind.notSure),
    ]) {
      testNow('$label is an answer: logged, shown, no longer left', (
        tester,
      ) async {
        await pump(
          tester,
          at(8, 5),
          items: listItems(iron: true),
          events: listDay(),
        );
        await tap(tester, find.text('Open the list'));
        await tap(tester, find.widgetWithText(Slab, label));
        final e = await last(tester);
        expect((e.kind, e.ref), (kind, item('iron')));
        expect(find.widgetWithText(Slab, 'Taken'), findsNothing);
        expect(find.widgetWithText(Slab, label), findsNothing);
        expect(inList(find.text(label)), findsOneWidget); // the answer
        expect(find.text('2 of 7 left'), findsOneWidget);
      });
    }
  });

  testNow('a write that fails leaves the row to answer again', (tester) async {
    await pump(
      tester,
      at(8, 5),
      items: listItems(iron: true),
      events: listDay(),
      extra: [
        logActionsProvider.overrideWith(
          (ref) async => FlakyLog(
            EventLog(ref.watch(databaseProvider)),
            ref.watch(clockProvider),
            await ref.watch(dayClockProvider.future),
          ),
        ),
      ],
    );
    await tap(tester, find.text('Open the list'));
    final before = (await logged(tester)).length;
    await tap(tester, find.widgetWithText(Slab, 'Taken'));
    expect(await logged(tester), hasLength(before)); // it failed
    await tap(tester, find.widgetWithText(Slab, 'Taken'));
    final e = await last(tester);
    expect((e.kind, e.ref), (EventKind.taken, item('iron')));
  });

  group('adding a task', () {
    testNow('"Add a task for today" offers the open tasks and logs '
        'taskPicked', (tester) async {
      await pump(tester, at(8, 5), items: listItems(), events: listDay());
      await tap(tester, find.text('Open the list'));
      await tap(tester, find.text('Add a task for today'));
      // Not the picked ones, not the timed Doctor.
      expect(inList(find.text('Buy a gift')), findsOneWidget);
      expect(inList(find.text('Wash the car')), findsOneWidget);
      expect(inList(find.text('Doctor')), findsNothing);
      expect(inList(find.text('Bank errand')), findsOneWidget); // its row

      await tap(tester, inList(find.text('Buy a gift')));
      final e = await last(tester);
      expect((e.kind, e.ref), (EventKind.taskPicked, item('gift')));
      expect(find.text('3 of 7 left'), findsOneWidget);
      expect(inList(find.text('Buy a gift')), findsOneWidget); // its row
      expect(find.text('Wash the car'), findsNothing); // the offer closed
    });

    testNow('a timed task picked does not count toward three', (tester) async {
      await pump(
        tester,
        at(8, 5),
        items: listItems(),
        events: [
          ...listDay(),
          ev(at(6, 2), item('gift'), EventKind.taskPicked),
          ev(at(6, 3), item('doctor'), EventKind.taskPicked), // timed
        ],
      );
      await tap(tester, find.text('Open the list'));
      await tap(tester, find.text('Add a task for today'));
      expect(find.text('Three for today'), findsOneWidget);

      await pump(
        tester,
        at(8, 5),
        items: listItems(),
        events: [
          ...listDay(),
          ev(at(6, 3), item('doctor'), EventKind.taskPicked),
        ],
      );
      await tap(tester, find.text('Open the list'));
      await tap(tester, find.text('Add a task for today'));
      expect(find.text('Three for today'), findsNothing);
      expect(inList(find.text('Buy a gift')), findsOneWidget);
    });

    testNow('a fourth pick is refused with a quiet "Three for today", '
        'never an error colour', (tester) async {
      await pump(
        tester,
        at(8, 5),
        items: listItems(),
        events: [
          ...listDay(),
          ev(at(6, 2), item('gift'), EventKind.taskPicked),
        ],
      );
      await tap(tester, find.text('Open the list'));
      final before = (await logged(tester)).length;
      await tap(tester, find.text('Add a task for today'));
      expect(find.text('Three for today'), findsOneWidget);
      expect(find.text('Wash the car'), findsNothing);
      expect(await logged(tester), hasLength(before));
      final t = tester.widget<Text>(find.text('Three for today'));
      expect(t.style!.color, MizanTokens.defaults().light.ink);
    });
  });

  testNow('"Not now" sets the list aside until the next card; the end '
      'card\'s list line opens it', (tester) async {
    await pump(tester, at(8, 5), items: listItems(), events: listDay());
    await tap(tester, find.text('Not now'));
    expect(find.text('Done until Dhuhr, 11:48'), findsOneWidget);
    expect(textOf(tester, listLineKey), "Today's list, 2 left");

    await tap(tester, find.text("Today's list, 2 left"));
    expect(find.text('Intake'), findsOneWidget); // back, and open
    await tester.ensureVisible(find.text('Not now'));
    await tap(tester, find.text('Not now'));
    expect(find.text('Done until Dhuhr, 11:48'), findsOneWidget);

    // Dhuhr is the next card; once it is prayed, the list is back.
    await moveTo(tester, at(11, 50));
    expect(find.text('Dhuhr'), findsOneWidget);
    await tap(tester, find.byKey(primaryKey));
    expect(find.text('2 of 6 left'), findsOneWidget);
  });

  testNow('copy scan: the list, the task offer and the refusal, in both '
      'languages', (tester) async {
    for (final lang in ['en', 'ar']) {
      await pump(
        tester,
        at(8, 5),
        items: listItems(iron: true),
        events: [
          ...listDay(),
          ev(at(6, 2), item('gift'), EventKind.taskPicked),
        ],
        lang: lang,
        arabicDigits: true,
      );
      await tap(tester, find.byKey(primaryKey)); // open the list
      await tap(tester, find.byKey(addTaskKey));
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        final s = t.data ?? t.textSpan?.toPlainText() ?? '';
        expect(badCopy(s), isFalse, reason: s);
        expect(s, isNot(contains('·')));
      }
      expect(tester.takeException(), isNull);
    }
  });
}
