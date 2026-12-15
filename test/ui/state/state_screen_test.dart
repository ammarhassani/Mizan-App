import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/design/clay/slab.dart';
import 'package:mizan/design/clay/wheel.dart';
import 'package:mizan/ui/day/day_screen.dart';
import 'package:mizan/ui/habits/habit_screen.dart';
import 'package:mizan/ui/menu_screen.dart';
import 'package:mizan/ui/now/now_screen.dart'
    show momentumKey, nextKey, primaryKey;
import 'package:mizan/ui/now/status_line.dart';
import 'package:mizan/ui/review/muhasabah_screen.dart';
import 'package:mizan/ui/review/stats_screen.dart';
import 'package:mizan/ui/state/state_screen.dart';
import 'package:mizan/ui/wall.dart' show BackMark;
import 'package:mizan_engine/mizan_engine.dart';

import '../axioms/axiom_test.dart' show open, press, show, testAxiom, turn;
import '../now/now_screen_test.dart' hide main;

/// Bukhari 2996, exactly as the spec quotes it (§6.9, fiqh D8).
const hadith =
    'إذا مرض العبد أو سافر كتب الله له مثل ما كان يعمل مقيمًا صحيحًا';
const fourDays =
    'Staying more than four days: pray in full, without combining.';
const ms = Duration(milliseconds: 1);

/// Unmounts even when the body fails, so one failure cannot hang the next.
void testState(String d, Future<void> Function(WidgetTester) body) =>
    testAxiom(d, body);

/// [type] started at 05:00 today.
LogEvent state(String type, [Map<String, Object?> more = const {}]) => ev(
  at(5, 0),
  const ItemRef.none(),
  EventKind.stateStarted,
  payload: {'type': type, ...more},
);

Future<List<LogEvent>> stateEvents(WidgetTester tester) async => [
  for (final e in await logged(tester))
    if (e.kind == EventKind.stateStarted || e.kind == EventKind.stateEnded) e,
];

Future<List<StatePeriod>> periods(WidgetTester tester) async =>
    statePeriodsFrom(EffectiveEvents(await logged(tester)));

bool sunk(WidgetTester tester, Key k) =>
    tester.widget<Slab>(find.byKey(k)).sunk ?? false;

Future<void> openState(WidgetTester tester) =>
    open(tester, const StateScreen());

/// Fails on any prayer's name, in either language, among the words on
/// screen (or [within]).
void scanPrayerNames(WidgetTester tester, String where, {Finder? within}) {
  const names = [
    'Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha', "Jumu'ah", //
    'الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء', 'الجمعة',
  ];
  final texts = within == null
      ? find.byType(Text)
      : find.descendant(of: within, matching: find.byType(Text));
  for (final t in tester.widgetList<Text>(texts)) {
    final w = t.data ?? t.textSpan?.toPlainText() ?? '';
    for (final n in names) {
      expect(w.contains(n), isFalse, reason: '$where: $w');
    }
  }
}

/// Every word on screen (onstage).
List<String> words(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(find.byType(Text)))
    t.data ?? t.textSpan?.toPlainText() ?? '',
];

String plannedEnd(CivilDate d) =>
    clock.mizanDayWindow(d).end.toUtc().toIso8601String();

void main() {
  setUpAll(loadContentAndFonts);

  group('starting and ending', () {
    testState('Excused and Sick: one tap each, no reason asked; a tap again '
        'ends', (tester) async {
      await pump(tester, at(12, 0));
      await openState(tester);
      // Nothing to type, before or after: no reason is ever asked.
      expect(find.byType(EditableText), findsNothing);
      await press(tester, find.byKey(excusedKey));
      var e = (await stateEvents(tester)).single;
      expect(e.kind, EventKind.stateStarted);
      expect(e.ref, const ItemRef.none());
      expect(e.payload, {'type': 'excused'});
      expect(sunk(tester, excusedKey), isTrue);
      expect(find.byType(EditableText), findsNothing);

      await moveTo(tester, at(12, 10));
      await press(tester, find.byKey(sickKey));
      e = (await stateEvents(tester)).last;
      expect(e.kind, EventKind.stateStarted);
      expect(e.payload, {'type': 'sick'});
      expect(sunk(tester, sickKey), isTrue);

      await moveTo(tester, at(12, 30));
      await press(tester, find.byKey(sickKey));
      e = (await stateEvents(tester)).last;
      expect(e.kind, EventKind.stateEnded);
      expect(e.payload, {'type': 'sick'});
      expect(sunk(tester, sickKey), isFalse);
      expect(sunk(tester, excusedKey), isTrue);
      expect(
        [for (final p in await periods(tester)) (p.type, p.endUtc)],
        [(StateType.excused, null), (StateType.sick, plainUtc(at(12, 30)))],
      );
    });

    testState('an optional planned end runs through the chosen day', (
      tester,
    ) async {
      await pump(tester, at(12, 0));
      await openState(tester);
      expect(find.text('None'), findsOneWidget); // no planned end by default
      await turn(tester, plannedEndKey, 3); // Wednesday 16 December
      await press(tester, find.byKey(sickKey));
      final e = (await stateEvents(tester)).single;
      expect(e.payload, {
        'type': 'sick',
        'plannedEndUtc': plannedEnd(day.addDays(2)),
      });
      expect(find.text('Until Wednesday 16 December'), findsOneWidget);
      // The wheel is shared: back to None for the next start.
      expect(tester.widget<ClayWheel>(find.byKey(plannedEndKey)).value, 0);
      // It ends by itself at the next Fajr.
      expect(
        (await periods(tester)).single.endUtc,
        DateTime.parse(plannedEnd(day.addDays(2))),
      );
    });

    testState('a double tap starts a state once', (tester) async {
      await pump(tester, at(12, 0));
      await openState(tester);
      final f = find.byKey(sickKey);
      await show(tester, f);
      await tester.tap(f);
      await tester.tap(f);
      await settle(tester);
      expect(await stateEvents(tester), hasLength(1));
    });

    testState('Menu, then My state, opens it', (tester) async {
      await pump(tester, at(12, 0));
      await press(tester, find.byKey(menuKey));
      expect(find.byType(MenuScreen), findsOneWidget);
      await press(tester, find.text('My state'));
      expect(find.byType(StateScreen), findsOneWidget);
    });
  });

  group('travelling', () {
    testState('asks the mode once: one tap on road or staying starts it', (
      tester,
    ) async {
      await pump(tester, at(12, 0));
      await openState(tester);
      // "Travelling" is the question, not a slab of its own.
      expect(
        find.ancestor(of: find.text('Travelling'), matching: find.byType(Slab)),
        findsNothing,
      );
      await press(tester, find.byKey(stayingKey));
      final e = (await stateEvents(tester)).single;
      expect(e.payload, {'type': 'travelling', 'travelMode': 'staying'});
      expect(sunk(tester, stayingKey), isTrue);
      expect(sunk(tester, roadKey), isFalse);
    });

    testState('switching mode: stateEnded, then stateStarted 1 ms later; '
        'the planned end and scope are kept; into Staying is an arrival (no '
        'since); a tap on the mode in force ends it', (tester) async {
      final planned = plannedEnd(day.addDays(6));
      await pump(
        tester,
        at(12, 0),
        events: [
          ...seed(),
          state('travelling', {
            'travelMode': 'road',
            'plannedEndUtc': planned,
            'added': ['passport'],
          }),
        ],
      );
      await openState(tester);
      expect(sunk(tester, roadKey), isTrue);
      await press(tester, find.byKey(stayingKey));
      final s = await stateEvents(tester);
      final (end, start) = (s[s.length - 2], s.last);
      expect(end.kind, EventKind.stateEnded);
      expect(end.payload, {'type': 'travelling'});
      expect(end.occurredAtUtc, plainUtc(at(12, 0)));
      expect(start.kind, EventKind.stateStarted);
      expect(start.occurredAtUtc, end.occurredAtUtc.add(ms));
      expect(start.payload, {
        'type': 'travelling',
        'plannedEndUtc': planned,
        'travelMode': 'staying',
        'added': ['passport'],
      });
      expect(
        [for (final p in await periods(tester)) (p.travelMode, p.endUtc)],
        [
          (TravelMode.road, plainUtc(at(12, 0))),
          (TravelMode.staying, DateTime.parse(planned)),
        ],
      );
      expect(sunk(tester, stayingKey), isTrue);
      expect(sunk(tester, roadKey), isFalse);

      // Back on the road: the stay it ends is kept as since (R28).
      await moveTo(tester, at(12, 30));
      await press(tester, find.byKey(roadKey));
      expect((await stateEvents(tester)).last.payload, {
        'type': 'travelling',
        'plannedEndUtc': planned,
        'travelMode': 'road',
        'added': ['passport'],
        'since': start.occurredAtUtc.toIso8601String(),
      });

      await moveTo(tester, at(13, 0));
      await press(tester, find.byKey(roadKey));
      final e = (await stateEvents(tester)).last;
      expect(e.kind, EventKind.stateEnded);
      expect(e.payload, {'type': 'travelling'});
      expect(sunk(tester, stayingKey), isFalse);
      expect(sunk(tester, roadKey), isFalse);
    });

    testState("a scope edit keeps the stay since arrival: still resident, no "
        "2 rak'ahs on Now (R28)", (tester) async {
      // Control: a stay with no planned end is shortened.
      await pump(
        tester,
        at(12, 0),
        events: [
          ...seed(),
          state('travelling', {'travelMode': 'staying'}),
        ],
      );
      expect(find.text("2 rak'ahs"), findsOneWidget);

      final arrival = at(12, 0, d: 9);
      await pump(
        tester,
        at(12, 0),
        events: [
          ...seed(),
          ev(
            arrival,
            const ItemRef.none(),
            EventKind.stateStarted,
            payload: {
              'type': 'travelling',
              'travelMode': 'staying',
              // Through Wednesday 16: over four days from arrival, under
              // three from today.
              'plannedEndUtc': plannedEnd(day.addDays(2)),
            },
          ),
        ],
      );
      expect(find.text("2 rak'ahs"), findsNothing);
      await openState(tester);
      expect(find.text(fourDays), findsOneWidget);
      await press(tester, find.byKey(scopeKey(StateType.travelling, 'gym')));
      expect(
        (await stateEvents(tester)).last.payload['since'],
        plainUtc(arrival).toIso8601String(),
      );
      expect(find.text(fourDays), findsOneWidget);
      await press(tester, find.byType(BackMark).last);
      expect(find.byType(StateScreen), findsNothing);
      expect(find.text("2 rak'ahs"), findsNothing);
    });

    testState('staying more than four days, under Ibn Baz: one neutral line', (
      tester,
    ) async {
      final noLimit = umm.copyWith(travelStayRule: TravelStayRule.noLimit);
      for (final (mode, until, settings, shown) in [
        (stayingKey, 5, umm, true), // through Friday 18: over four days
        (stayingKey, 4, umm, false), // through Thursday 17
        (stayingKey, 0, umm, false), // no planned end
        (roadKey, 5, umm, false),
        (stayingKey, 5, noLimit, false), // Ibn Uthaymeen's view
      ]) {
        await pump(tester, at(12, 0), settings: settings);
        await openState(tester);
        await turn(tester, plannedEndKey, until);
        await press(tester, find.byKey(mode));
        expect(
          find.text(fourDays),
          shown ? findsOneWidget : findsNothing,
          reason: '$mode $until ${settings.travelStayRule}',
        );
      }
      await pump(tester, at(12, 0), lang: 'ar');
      await openState(tester);
      await turn(tester, plannedEndKey, 5);
      await press(tester, find.byKey(stayingKey));
      expect(
        find.text('من نوى الإقامة أكثر من أربعة أيام: يُتمّ الصلاة ولا يجمع'),
        findsOneWidget,
      );
    });
  });

  group('the reward line', () {
    testState('Sick and Travelling quote Bukhari 2996; Excused is a hope, '
        '«يُرجى»', (tester) async {
      for (final lang in ['en', 'ar']) {
        final ref = lang == 'en' ? 'Bukhari 2996' : 'البخاري 2996';
        for (final s in [
          state('sick'),
          state('travelling', {'travelMode': 'road'}),
        ]) {
          await pump(tester, at(12, 0), events: [...seed(), s], lang: lang);
          await openState(tester);
          expect(find.textContaining(hadith), findsOneWidget, reason: lang);
          expect(find.textContaining(ref), findsOneWidget, reason: lang);
        }
        await pump(
          tester,
          at(12, 0),
          events: [...seed(), state('excused')],
          lang: lang,
        );
        await openState(tester);
        expect(find.textContaining(hadith), findsNothing);
        expect(
          find.textContaining(lang == 'en' ? 'is hoped' : 'يُرجى'),
          findsOneWidget,
          reason: lang,
        );
      }
      // In Arabic digits too.
      await pump(
        tester,
        at(12, 0),
        events: [...seed(), state('sick')],
        lang: 'ar',
        arabicDigits: true,
      );
      await openState(tester);
      expect(find.textContaining('البخاري ٢٩٩٦'), findsOneWidget);
    });

    testState('Sick and Travelling together: the hadith once', (tester) async {
      await pump(
        tester,
        at(12, 0),
        events: [
          ...seed(),
          state('sick'),
          state('travelling', {'travelMode': 'road'}),
        ],
      );
      await openState(tester);
      expect(find.textContaining(hadith), findsOneWidget);
    });

    testState('while Travelling it is never a reason to skip: nothing is '
        'covered by default, no word of skipping', (tester) async {
      for (final lang in ['en', 'ar']) {
        await pump(
          tester,
          at(12, 0),
          events: [
            ...seed(),
            state('travelling', {'travelMode': 'road'}),
          ],
          lang: lang,
        );
        await openState(tester);
        expect(find.textContaining(hadith), findsOneWidget);
        // Below what it covers, never above it as a reason (Ibn Uthaymeen,
        // tape 309).
        final quote = tester.getRect(find.textContaining(hadith)).top;
        expect(
          quote,
          greaterThan(
            tester
                .getRect(
                  find.text(lang == 'en' ? 'What this covers' : 'ما يشمله'),
                )
                .bottom,
          ),
        );
        for (final i in fixture()) {
          if (i.critical || i.kind == ItemKind.axiom) continue;
          final k = scopeKey(StateType.travelling, i.id);
          expect(sunk(tester, k), isFalse, reason: i.id);
          expect(tester.getRect(find.byKey(k)).bottom, lessThan(quote));
        }
        for (final w in words(tester)) {
          expect(
            RegExp(
              r"skip|pause|freez|no need|need not|don't need|"
              'اترك|تترك|توقف|إيقاف|لا حاجة',
              caseSensitive: false,
            ).hasMatch(w),
            isFalse,
            reason: w,
          );
          expect(badCopy(w), isFalse, reason: w);
        }
      }
    });
  });

  group('scope', () {
    testState('What this covers: the default scope; a tap removes or adds, '
        'written as a new start after an end', (tester) async {
      await pump(tester, at(12, 0), events: [...seed(), state('sick')]);
      await openState(tester);
      expect(find.text('What this covers'), findsOneWidget);
      Key k(String id) => scopeKey(StateType.sick, id);
      // Sick: life habits, voluntary worship and commitments; intake and
      // tasks go on. Critical intake is never offered.
      for (final (id, covered) in [
        ('gym', true),
        ('quran', true),
        ('qiyam', true),
        ('work', true),
        ('creatine', false),
        ('water', false),
        ('doctor', false),
      ]) {
        expect(sunk(tester, k(id)), covered, reason: id);
      }
      expect(find.byKey(k('metformin')), findsNothing);
      expect(find.text('Fast cards are optional.'), findsOneWidget);
      expect(find.text('From tomorrow'), findsNothing);

      await press(tester, find.byKey(k('gym')));
      var s = await stateEvents(tester);
      expect(s[s.length - 2].kind, EventKind.stateEnded);
      expect(s[s.length - 2].payload, {'type': 'sick'});
      expect(s.last.kind, EventKind.stateStarted);
      expect(s.last.occurredAtUtc, s[s.length - 2].occurredAtUtc.add(ms));
      // A scope edit keeps the period's own start as since (R28).
      final since = plainUtc(at(5, 0)).toIso8601String();
      expect(s.last.payload, {
        'type': 'sick',
        'removed': ['gym'],
        'since': since,
      });
      expect(sunk(tester, k('gym')), isFalse);
      // A removal holds from tomorrow: today stays as it was (R27).
      expect(find.text('From tomorrow'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(scopeNoteKey(StateType.sick, 'gym')),
          matching: find.text('From tomorrow'),
        ),
        findsOneWidget,
      );

      await moveTo(tester, at(12, 1));
      await press(tester, find.byKey(k('creatine')));
      await moveTo(tester, at(12, 2));
      await press(tester, find.byKey(k('work')));
      s = await stateEvents(tester);
      expect(s.last.payload, {
        'type': 'sick',
        'added': ['creatine'],
        'removed': ['gym', 'work'],
        'since': since,
      });
      final p = (await periods(tester)).last;
      expect(p.endUtc, isNull);
      expect(p.addedItemIds, {'creatine'});
      expect(p.removedItemIds, {'gym', 'work'});
      expect(sunk(tester, k('creatine')), isTrue);
      expect(sunk(tester, k('work')), isFalse);
      // An addition holds at once; both removals from tomorrow.
      expect(find.text('From tomorrow'), findsNWidgets(2));
      // The start, then an end and a start for each of the three changes.
      expect(s, hasLength(7));
    });

    testState('a removal says «من الغد» in Arabic', (tester) async {
      await pump(
        tester,
        at(12, 0),
        events: [...seed(), state('sick')],
        lang: 'ar',
      );
      await openState(tester);
      await press(tester, find.byKey(scopeKey(StateType.sick, 'gym')));
      expect(find.text('من الغد'), findsOneWidget);
    });

    testState('Excused: prayers and fasts are named and never offered; '
        'commitments are not offered', (tester) async {
      Item tagged(String id, String tag) => makeItem(
        id,
        id,
        ItemKind.habit,
        anytimeDay,
        habitClass: HabitClass.worshipVoluntary,
      ).copyWith(tags: {tag});
      await pump(
        tester,
        at(12, 0),
        items: [
          ...fixture(),
          tagged('duha', kTagPrayer),
          tagged('ayyam', kTagFast),
        ],
        events: [...seed(), state('excused')],
      );
      await openState(tester);
      // Removing one would bring its card back while excused.
      for (final id in ['duha', 'ayyam']) {
        expect(
          find.byKey(scopeKey(StateType.excused, id)),
          findsNothing,
          reason: id,
        );
      }
      expect(
        find.text(
          'Prayers and fasts are hidden. Prayer times still anchor your '
          'items.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(scopeKey(StateType.excused, 'work')), findsNothing);
      expect(sunk(tester, scopeKey(StateType.excused, 'gym')), isFalse);
    });
  });

  group('Excused Quran', () {
    testState('the setting quotes the scholars, never "scholars differ"; on, '
        'Quran habits are covered', (tester) async {
      for (final (lang, must, never) in [
        (
          'en',
          ['Ibn Baz', 'Ibn Uthaymeen', 'from memory', 'wird', 'gloves'],
          ['differ', 'disagree'],
        ),
        (
          'ar',
          ['ابن باز', 'ابن عثيمين', 'عن ظهر قلب', 'الورد', 'القفازين'],
          ['اختلف', 'خلاف'],
        ),
      ]) {
        await pump(
          tester,
          at(12, 0),
          events: [...seed(), state('excused')],
          lang: lang,
        );
        await openState(tester);
        final all = words(tester).join('\n');
        for (final w in must) {
          expect(all, contains(w), reason: lang);
        }
        for (final w in never) {
          expect(all, isNot(contains(w)), reason: lang);
        }
      }
      // Off by default: Quran habits go on.
      expect(sunk(tester, quranKey), isFalse);
      expect(sunk(tester, scopeKey(StateType.excused, 'quran')), isFalse);
      await press(tester, find.byKey(quranKey));
      final saved = await tester.runAsync(
        () => SettingsRepository(db).prayerSettings(),
      );
      expect(saved!.quranInExcused, isTrue);
      expect(sunk(tester, quranKey), isTrue);
      expect(sunk(tester, scopeKey(StateType.excused, 'quran')), isTrue);
    });
  });

  group('the status line', () {
    testState('one quiet line for Sick or Travelling, never for Excused', (
      tester,
    ) async {
      Finder inStatus(Finder f) =>
          find.descendant(of: find.byType(StatusLine), matching: f);
      for (final (lang, events, line) in [
        (
          'en',
          [
            state('travelling', {'travelMode': 'staying'}),
          ],
          'Travelling, staying',
        ),
        ('en', [state('travelling')], 'Travelling, on the road'),
        ('en', [state('sick')], 'Sick'),
        (
          'en',
          [
            state('sick'),
            state('travelling', {'travelMode': 'staying'}),
          ],
          'Sick, Travelling, staying',
        ),
        (
          'ar',
          [
            state('travelling', {'travelMode': 'staying'}),
          ],
          'سفر، نازل في مدينة',
        ),
      ]) {
        await pump(
          tester,
          at(12, 0),
          items: const [],
          events: events,
          lang: lang,
        );
        expect(inStatus(find.text(line)), findsOneWidget, reason: line);
      }
      // Excused: the time alone.
      await pump(
        tester,
        at(12, 0),
        items: const [],
        events: [state('excused')],
      );
      expect(inStatus(find.byType(Text)), findsOneWidget);
      // An ended state: no line.
      await pump(
        tester,
        at(12, 0),
        items: const [],
        events: [
          state('sick'),
          ev(
            at(6, 0),
            const ItemRef.none(),
            EventKind.stateEnded,
            payload: const {'type': 'sick'},
          ),
        ],
      );
      expect(inStatus(find.byType(Text)), findsOneWidget);
    });
  });

  group('privacy (red line 10)', () {
    // Muhasabah and Stats read the days Excused hides: Fajr prayed and
    // Duha (a Sunnah prayer, hidden while Excused) kept right through them.
    final excusedWord = RegExp(
      'excus|menstru|postpartum|عذر|حيض|نفاس',
      caseSensitive: false,
    );
    for (final lang in ['en', 'ar']) {
      testState('no Now, day, habit, muhasabah or stats screen names an '
          'excused day ($lang)', (tester) async {
        final excused = [
          // Last week, ended; and since Saturday, still in force.
          ev(
            at(5, 0, d: 7),
            const ItemRef.none(),
            EventKind.stateStarted,
            payload: const {'type': 'excused'},
          ),
          ev(
            at(5, 0, d: 9),
            const ItemRef.none(),
            EventKind.stateEnded,
            payload: const {'type': 'excused'},
          ),
          ev(
            at(5, 0, d: 12),
            const ItemRef.none(),
            EventKind.stateStarted,
            payload: const {'type': 'excused'},
          ),
        ];
        void scan(String where) {
          for (final w in words(tester)) {
            expect(excusedWord.hasMatch(w), isFalse, reason: '$where: $w');
          }
        }

        final duha = makeItem(
          'duha',
          'Duha',
          ItemKind.habit,
          anytimeDay,
        ).copyWith(habitClass: HabitClass.worshipVoluntary, tags: {kTagPrayer});
        final kept = [
          for (var d = from; d.compareTo(day) < 0; d = d.addDays(1)) ...[
            prayed(PrayerId.fajr, at(5, 30, d: d.day), on: d),
            ev(at(9, 0, d: d.day), item('duha'), EventKind.done),
          ],
        ];
        await pump(
          tester,
          at(12, 0),
          items: [...fixture(), duha],
          events: [...seed(), ...kept, ...excused],
          lang: lang,
        );
        scan('Now');
        await open(tester, const DayScreen());
        scan('day');
        await open(tester, const DayScreen(day: CivilDate(2026, 12, 8)));
        scan('a past excused day');
        await open(tester, const HabitScreen('quran'));
        scan('habit');
        await open(tester, const MenuScreen());
        scan('menu');
        for (final (row, screen) in [
          (lang == 'en' ? 'Muhasabah' : 'المحاسبة', MuhasabahScreen),
          (lang == 'en' ? 'Stats' : 'الإحصاءات', StatsScreen),
        ]) {
          await press(tester, find.text(row));
          expect(find.byType(screen), findsOneWidget);
          scan(row);
          await tester.tap(find.byType(BackMark).last);
          await settle(tester);
        }
        // The state screen is the one place it is named.
        await openState(tester);
        expect(words(tester).any(excusedWord.hasMatch), isTrue);
      });

      testState("while Excused, Now's lines and end card name no prayer, "
          'only its time ($lang)', (tester) async {
        void scan(String where) => scanPrayerNames(tester, where);

        await pump(
          tester,
          at(12, 0),
          items: [
            for (final n in ['Read', 'Walk', 'Stretch'])
              makeItem(n.toLowerCase(), n, ItemKind.habit, const [
                WindowTiming(ClockRef(12, 0), ClockRef(13, 0)),
              ]),
          ],
          events: [state('excused')],
          lang: lang,
        );
        // Three due: the momentum line ("2 more before …").
        expect(find.byKey(momentumKey), findsOneWidget);
        scan('momentum');
        await press(tester, find.byKey(primaryKey));
        await press(tester, find.byKey(primaryKey));
        // The last card: its Then line would name the next prayer.
        expect(find.byKey(nextKey), findsNothing);
        scan('then');
        await press(tester, find.byKey(primaryKey));
        // The end: Asr's time alone.
        expect(
          find.text(lang == 'en' ? 'Done until 14:47' : 'تمّ كل شيء حتى 14:47'),
          findsOneWidget,
        );
        scan('end');
      });

      testState('while Excused, an item after a prayer gives its time, on '
          "Now's cards and Then line and in the muhasabah's small step, "
          'never its name ($lang)', (tester) async {
        void scan(String where, [Finder? within]) =>
            scanPrayerNames(tester, where, within: within);
        Item after(String id, String name, AnchorRef a, [TimeRef? until]) =>
            makeItem(id, name, ItemKind.habit, [
              AfterEventTiming(a, deadline: until),
            ]);
        await pump(
          tester,
          at(15, 0),
          items: [
            after(
              'wird',
              'Wird',
              const PrayerEndAnchor(PrayerId.fajr),
              const ClockRef(16, 0),
            ),
            after('tasbih', 'Tasbih', const PrayerStartAnchor(PrayerId.asr)),
            after('adhkar', 'Adhkar', const PrayerStartAnchor(PrayerId.asr)),
          ],
          events: [state('excused')],
          lang: lang,
        );
        // The wird's card ("After 06:29"), and the Then line naming the
        // card after it, grouped after Asr ("After 14:47").
        expect(find.textContaining('06:29'), findsOneWidget);
        expect(find.textContaining('14:47'), findsOneWidget);
        scan('card and Then line');
        // The wird's time over: the group is on the wall, by its time.
        await moveTo(tester, at(16, 30));
        expect(find.text('Tasbih'), findsOneWidget);
        expect(find.textContaining('14:47'), findsOneWidget);
        scan('the after-Asr card');
        // The evening: the small step for tomorrow, the wird, by its time.
        await moveTo(tester, at(22, 0));
        await open(tester, const MuhasabahScreen());
        expect(find.byKey(nextStepKey), findsOneWidget);
        for (final k in [nextStepKey, returnKey]) {
          scan('muhasabah', find.byKey(k));
        }
      });
    }
  });

  testState('2x Arabic at 360x640: every state and scope toggle is reachable', (
    tester,
  ) async {
    await pump(
      tester,
      at(12, 0),
      events: [...seed(), state('excused')],
      lang: 'ar',
      scale: 2,
      size: const Size(360, 640),
    );
    await openState(tester);
    final screen = Offset.zero & tester.view.physicalSize;
    for (final k in [
      plannedEndKey,
      excusedKey,
      scopeKey(StateType.excused, 'quran'),
      quranKey,
      sickKey,
      roadKey,
      stayingKey,
    ]) {
      final f = find.byKey(k);
      await show(tester, f);
      expect(f.hitTestable(), findsOneWidget, reason: '$k');
      expect(screen.intersect(tester.getRect(f)), tester.getRect(f));
    }
    await press(tester, find.byKey(stayingKey));
    await show(tester, find.byKey(scopeKey(StateType.travelling, 'gym')));
    expect(
      find.byKey(scopeKey(StateType.travelling, 'gym')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
