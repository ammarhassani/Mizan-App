import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/ui/editor/item_editor.dart';
import 'package:mizan/ui/editor/stop_link.dart';
import 'package:mizan/ui/now/now_screen.dart' show menuKey;
import 'package:mizan/ui/tasks/task_list_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../axioms/axiom_test.dart' hide main;
import '../now/now_screen_test.dart' hide main;

Item errand(String id, String name, int startDay, {CivilDate? deadline}) =>
    makeItem(
      id,
      name,
      ItemKind.task,
      anytimeDay,
    ).copyWith(startDate: CivilDate(2026, 12, startDay), deadline: deadline);

List<Item> items({CivilDate? giftDeadline}) => [
  ...fixture(),
  errand('bank', 'Bank errand', 5),
  errand('gift', 'Buy a gift', 3, deadline: giftDeadline),
  errand('car', 'Wash the car', 2),
];

Future<List<LogEvent>> kinds(WidgetTester tester, EventKind k) async => [
  for (final e in await logged(tester))
    if (e.kind == k) e,
];

Finder row(String name) => find.text(name);

double top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

void main() {
  setUpAll(loadContentAndFonts);

  testAxiom('three sections, oldest first, no overdue and no red', (
    tester,
  ) async {
    await pump(tester, at(8, 5), items: items());
    await open(tester, const TaskListScreen());
    expect(find.text('For today'), findsOneWidget);
    expect(find.text('Still open'), findsOneWidget);
    expect(find.text('Coming up'), findsOneWidget);
    // The passport is picked (seed); the doctor is a timed task today.
    final order = [
      'For today',
      'Renew passport',
      'Still open',
      'Wash the car', // from 2 December
      'Buy a gift', // 3
      'Bank errand', // 5
      'Coming up',
      'Doctor',
    ];
    final ys = [for (final s in order) top(tester, row(s))];
    expect(ys, [...ys]..sort());
    expect(find.text('Monday at 16:30'), findsOneWidget);
    for (final w in tester.widgetList<Text>(find.byType(Text))) {
      expect(badCopy(w.data ?? ''), isFalse, reason: w.data);
    }
  });

  testAxiom('pick a task: taskPicked, and it moves to For today', (
    tester,
  ) async {
    await pump(tester, at(8, 5), items: items());
    await open(tester, const TaskListScreen());
    await press(tester, find.byKey(pickKey('car')));
    final p = await kinds(tester, EventKind.taskPicked);
    expect(p.last.ref, item('car'));
    expect(
      top(tester, row('Wash the car')) < top(tester, find.text('Still open')),
      isTrue,
    );
  });

  testAxiom('a fourth pick says "Three for today" and logs nothing', (
    tester,
  ) async {
    final seeded = [
      ...seed(),
      ev(at(6, 1), item('bank'), EventKind.taskPicked),
      ev(at(6, 2), item('gift'), EventKind.taskPicked),
    ];
    await pump(tester, at(8, 5), items: items(), events: seeded);
    await open(tester, const TaskListScreen());
    expect(find.text('Three for today'), findsNothing);
    await press(tester, find.byKey(pickKey('car')));
    expect(find.text('Three for today'), findsOneWidget);
    expect(await kinds(tester, EventKind.taskPicked), hasLength(3));
  });

  testAxiom('done on a still-open row logs the engine key; it leaves', (
    tester,
  ) async {
    await pump(tester, at(8, 5), items: items());
    await open(tester, const TaskListScreen());
    await press(tester, row('Wash the car'));
    final d = (await kinds(tester, EventKind.done)).last;
    expect(d.ref, item('car'));
    expect(d.occurrenceKey, key(item('car')));
    expect(find.text('Wash the car'), findsNothing);
  });

  testAxiom('a recurring errand done comes back on its next due day (M2)', (
    tester,
  ) async {
    final plants = makeItem(
      'plants',
      'Water the plants',
      ItemKind.task,
      anytimeDay,
      repeat: const WeekdaysRepeat({DateTime.monday}),
    );
    // Done last Monday: due again today, Monday.
    await pump(
      tester,
      at(8, 5),
      items: [...items(), plants],
      events: [
        ...seed(),
        ev(
          at(9, 0, d: 7),
          item('plants'),
          EventKind.done,
          key: key(item('plants'), 0, const CivilDate(2026, 12, 7)),
        ),
      ],
    );
    await open(tester, const TaskListScreen());
    expect(row('Water the plants'), findsOneWidget);
    await press(tester, row('Water the plants'));
    // Done today: gone until next Monday.
    expect(row('Water the plants'), findsNothing);
  });

  testAxiom('a quick second pick cannot make a fourth', (tester) async {
    final seeded = [
      ...seed(),
      ev(at(6, 1), item('bank'), EventKind.taskPicked),
    ];
    await pump(tester, at(8, 5), items: items(), events: seeded);
    await open(tester, const TaskListScreen());
    final a = find.byKey(pickKey('car')), b = find.byKey(pickKey('gift'));
    await show(tester, a);
    await tester.tap(a);
    await tester.tap(b);
    await settle(tester);
    expect(await kinds(tester, EventKind.taskPicked), hasLength(3));
    expect(find.text('Three for today'), findsOneWidget);
  });

  testAxiom('"Not today" unpicks', (tester) async {
    await pump(tester, at(8, 5), items: items());
    await open(tester, const TaskListScreen());
    await press(tester, find.byKey(unpickKey('passport')));
    final u = await kinds(tester, EventKind.taskUnpicked);
    expect(u.single.ref, item('passport'));
  });

  testAxiom('a deadline of today joins For today as "Due today"', (
    tester,
  ) async {
    await pump(tester, at(8, 5), items: items(giftDeadline: day));
    await open(tester, const TaskListScreen());
    expect(find.text('Due today'), findsOneWidget);
    expect(
      top(tester, row('Buy a gift')) < top(tester, find.text('Still open')),
      isTrue,
    );
    expect(
      find.textContaining(RegExp('overdue', caseSensitive: false)),
      findsNothing,
    );
  });

  testAxiom('an earlier deadline rolls forward quietly', (tester) async {
    await pump(
      tester,
      at(8, 5),
      items: items(giftDeadline: const CivilDate(2026, 12, 10)),
    );
    await open(tester, const TaskListScreen());
    expect(find.text('Due today'), findsNothing);
    expect(
      top(tester, row('Buy a gift')) < top(tester, find.text('Still open')),
      isTrue,
    );
  });

  testAxiom('done logs done with the queue entry\'s occurrence key', (
    tester,
  ) async {
    await pump(tester, at(8, 5), items: items());
    await open(tester, const TaskListScreen());
    await press(tester, row('Renew passport'));
    final d = (await kinds(tester, EventKind.done)).last;
    expect(d.ref, item('passport'));
    expect(d.occurrenceKey, key(item('passport')));
  });

  testAxiom('a timed task on the wall is done with its card\'s key', (
    tester,
  ) async {
    await pump(tester, at(16, 35), items: items());
    await open(tester, const TaskListScreen());
    await press(tester, find.byKey(const ValueKey('timed-doctor')));
    final d = (await kinds(tester, EventKind.done)).last;
    expect(d.ref, item('doctor'));
    expect(d.occurrenceKey, key(item('doctor')));
  });

  testAxiom('New task opens the editor on a task', (tester) async {
    await pump(tester, at(8, 5), items: items());
    await open(tester, const TaskListScreen());
    await press(tester, find.byKey(newTaskKey));
    expect(find.byType(ItemEditor), findsOneWidget);
    expect(
      tester.widget<ItemEditor>(find.byType(ItemEditor)).kind,
      ItemKind.task,
    );
  });

  testAxiom('every task opens its editor from Edit; Stop there takes it '
      'off the list from today', (tester) async {
    await pump(tester, at(8, 5), items: items());
    await open(tester, const TaskListScreen());
    for (final id in ['passport', 'car', 'doctor']) {
      expect(find.byKey(editTaskKey(id)), findsOneWidget, reason: id);
    }
    await press(tester, find.byKey(editTaskKey('car')));
    expect(tester.widget<ItemEditor>(find.byType(ItemEditor)).itemId, 'car');
    await press(tester, find.byKey(stopKey));
    await press(tester, find.byKey(stopConfirmKey));
    expect(find.byType(TaskListScreen), findsOneWidget);
    expect(find.text('Wash the car'), findsNothing);
  });

  testAxiom('the menu leads to the task list', (tester) async {
    await pump(tester, at(8, 5), items: items());
    await press(tester, find.byKey(menuKey));
    await press(tester, find.text('Tasks'));
    expect(find.byType(TaskListScreen), findsOneWidget);
  });

  testAxiom('2x Arabic at 360x640: New task is reachable', (tester) async {
    await pump(
      tester,
      at(8, 5),
      items: items(),
      lang: 'ar',
      scale: 2,
      size: const Size(360, 640),
    );
    await open(tester, const TaskListScreen());
    final f = find.byKey(newTaskKey);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    expect(f.hitTestable(), findsOneWidget);
    for (final g in [row('Renew passport'), find.byKey(pickKey('car'))]) {
      await tester.ensureVisible(g);
      await tester.pumpAndSettle();
      expect(g.hitTestable(), findsOneWidget);
    }
  });
}
