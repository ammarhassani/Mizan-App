import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/l10n_ext.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/app/ui_providers.dart';
import 'package:mizan/ui/now/cards/card_input.dart' show refTitle;
import 'package:mizan/ui/menu_screen.dart';
import 'package:mizan/ui/now/now_screen.dart' show menuKey;
import 'package:mizan/ui/review/muhasabah_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../axioms/axiom_test.dart' show open, press, testAxiom;
import '../now/now_screen_test.dart' hide main;
import '../state/state_screen_test.dart' show words;

/// Fajr prayed at 05:30 on the 28 days before today but every third (19 of
/// them), from 16 November.
List<LogEvent> fajrs({int back = 28}) => [
  for (var i = back; i >= 1; i--)
    if (i % 3 != 0)
      prayed(
        PrayerId.fajr,
        at(5, 30).subtract(Duration(days: i)),
        on: day.addDays(-i),
      ),
];

LogEvent excused(tz.TZDateTime from, [tz.TZDateTime? to]) => ev(
  from,
  const ItemRef.none(),
  to == null ? EventKind.stateStarted : EventKind.stateEnded,
  payload: const {'type': 'excused'},
);

Finder inSection(Key k, Finder f) =>
    find.descendant(of: find.byKey(k), matching: f);

Future<void> openMuhasabah(WidgetTester tester) =>
    open(tester, const MuhasabahScreen());

final noScore = RegExp(
  r'accept|hasanat|total|score|%|٪|تقبل|مقبول|حسنات|مجموع',
  caseSensitive: false,
);

void main() {
  setUpAll(loadContentAndFonts);

  testAxiom('blessings to thank for: today\'s done; to return to: what is '
      'open, never a dose, with no shame word, no total and no "accepted"', (
    tester,
  ) async {
    await pump(
      tester,
      at(22, 0),
      events: [
        ...seed(),
        prayed(PrayerId.fajr, at(5, 30)),
        took('metformin', 0, at(8, 2)),
        prayed(PrayerId.dhuhr, at(12, 0)),
      ],
    );
    await openMuhasabah(tester);
    expect(find.text('Blessings to thank for'), findsOneWidget);
    for (final name in ['Fajr', 'Metformin', 'Dhuhr']) {
      expect(inSection(blessingsKey, find.text(name)), findsOneWidget);
    }
    expect(find.text('To return to'), findsOneWidget);
    for (final name in ['Asr', 'Maghrib', 'Vitamin D', 'Quran wird']) {
      expect(inSection(returnKey, find.text(name)), findsOneWidget);
    }
    // The 20:00 dose is unanswered: never "to return to" (no dose advice).
    expect(inSection(returnKey, find.text('Metformin')), findsNothing);
    for (final w in words(tester)) {
      expect(badCopy(w), isFalse, reason: w);
      expect(noScore.hasMatch(w), isFalse, reason: w);
    }
  });

  testAxiom("Friday's Dhuhr is thanked for as Jumu'ah, as Now names it", (
    tester,
  ) async {
    const friday = CivilDate(2026, 12, 18);
    await pump(
      tester,
      at(22, 0, d: 18),
      events: [
        ...seed(),
        prayed(PrayerId.dhuhr, at(12, 0, d: 18), on: friday),
      ],
    );
    await openMuhasabah(tester);
    expect(inSection(blessingsKey, find.text("Jumu'ah")), findsOneWidget);
    expect(inSection(blessingsKey, find.text('Dhuhr')), findsNothing);
  });

  testAxiom("a ref is named by refTitle: a prayer, Jumu'ah, an item, a "
      'season card', (tester) async {
    await pump(tester, at(22, 0));
    await openMuhasabah(tester);
    final context = tester.element(find.byType(MuhasabahScreen));
    final c = ProviderScope.containerOf(context);
    final ctx = c.read(nowViewProvider).value!.ctx;
    final seasons = c.read(contentProvider).value!.seasons;
    String name(ItemRef r, {bool jumuah = false}) =>
        refTitle(context, r, ctx, seasons, jumuah: jumuah);
    expect(name(ItemRef.prayer(PrayerId.fajr)), 'Fajr');
    expect(name(ItemRef.prayer(PrayerId.dhuhr), jumuah: true), "Jumu'ah");
    expect(name(const ItemRef.item('metformin')), 'Metformin');
    final card = seasons.cards.first;
    expect(name(ItemRef.season(card.id)), context.pick(card.title));
  });

  testAxiom('the five prayers within their window, privately: "19 of the '
      'last 28 days"', (tester) async {
    await pump(tester, at(22, 0), events: [...seed(), ...fajrs()]);
    await openMuhasabah(tester);
    expect(find.text('Only you see this.'), findsOneWidget);
    expect(
      inSection(prayersKey, find.text('Fajr: 19 of the last 28 days')),
      findsOneWidget,
    );
    for (final p in ['Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
      expect(
        inSection(prayersKey, find.textContaining('$p: ')),
        findsOneWidget,
      );
    }
  });

  testAxiom('Excused days: no gap, no label, the same "of the last 28" '
      'wording', (tester) async {
    final events = [
      ...seed(),
      ...fajrs(back: 40),
      excused(at(12, 0, mo: 11, d: 20)),
      excused(at(12, 0, mo: 11, d: 24), at(12, 0, mo: 11, d: 24)),
      // In force today, too.
      excused(at(5, 0)),
    ];
    final c = prayerConsistency(
      PrayerId.fajr,
      day,
      events: EffectiveEvents(events),
      periods: statePeriodsFrom(EffectiveEvents(events)),
      clock: clock,
    );
    expect(c.of, 28);
    await pump(tester, at(22, 0), events: events);
    await openMuhasabah(tester);
    expect(
      inSection(
        prayersKey,
        find.text('Fajr: ${c.withinWindow} of the last 28 days'),
      ),
      findsOneWidget,
    );
    // No prayer is open or done today.
    for (final k in [blessingsKey, returnKey]) {
      for (final p in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
        expect(inSection(k, find.text(p)), findsNothing);
      }
    }
  });

  testAxiom('it ends with one small step: the first open habit with its '
      'anchor, for tomorrow', (tester) async {
    await pump(tester, at(22, 0));
    await openMuhasabah(tester);
    expect(find.text('One small step for tomorrow'), findsOneWidget);
    expect(inSection(nextStepKey, find.text('Quran wird')), findsOneWidget);
    expect(inSection(nextStepKey, find.text('After Asr')), findsOneWidget);
    // Last on the screen.
    final bottoms = [
      for (final t in tester.widgetList<Text>(find.byType(Text)))
        tester.getRect(find.byWidget(t)).bottom,
    ];
    expect(
      tester.getRect(find.byKey(nextStepKey)).bottom,
      greaterThanOrEqualTo(bottoms.reduce((a, b) => a > b ? a : b)),
    );
  });

  testAxiom('the small step names every anchor after "After": sunrise too', (
    tester,
  ) async {
    await pump(
      tester,
      at(22, 0),
      items: [
        ...fixture(),
        makeItem('duha', 'Duha', ItemKind.habit, const [
          AfterEventTiming(SunriseAnchor(), deadline: ClockRef(9, 0)),
        ]),
      ],
    );
    await openMuhasabah(tester);
    expect(inSection(nextStepKey, find.text('Duha')), findsOneWidget);
    expect(inSection(nextStepKey, find.text('After sunrise')), findsOneWidget);
  });

  for (final (lang, quote, by) in [
    ('en', 'Take yourselves to account', 'Umar ibn al-Khattab'),
    ('ar', 'حاسبوا أنفسكم', 'عمر بن الخطاب'),
  ]) {
    testAxiom('the quote is Umar\'s, not the Prophet\'s ($lang)', (
      tester,
    ) async {
      await pump(tester, at(22, 0), lang: lang);
      await openMuhasabah(tester);
      expect(find.textContaining(quote), findsOneWidget);
      expect(find.textContaining(by), findsOneWidget);
      expect(find.textContaining(RegExp('Prophet|النبي|ﷺ')), findsNothing);
    });
  }

  testAxiom('Menu, then Muhasabah, opens it', (tester) async {
    await pump(tester, at(22, 0));
    await press(tester, find.byKey(menuKey));
    expect(find.byType(MenuScreen), findsOneWidget);
    await press(tester, find.text('Muhasabah'));
    expect(find.byType(MuhasabahScreen), findsOneWidget);
  });
}
