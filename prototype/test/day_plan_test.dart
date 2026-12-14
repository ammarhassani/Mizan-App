import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/day/plan.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/strings.dart';
import 'package:mizan_prototype/tokens.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(initEngineTimeZones);

  tz.TZDateTime at(int day, int h, int m) =>
      tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, day, h, m);

  Item habit(String id, Timing timing) => Item(
    id: id,
    kind: ItemKind.habit,
    name: id,
    timings: [timing],
    repeat: const DailyRepeat(),
    startDate: const CivilDate(2026, 12, 1),
    habitClass: HabitClass.life,
  );

  /// The fixture day planned, plus [more] items and [events].
  DayPlan planned({
    Lang lang = Lang.en,
    List<Item> more = const [],
    List<LogEvent> events = const [],
  }) {
    final ctx = fixtureContext(at(14, 12, 0), [
      ...fixtureSeedEvents(),
      ...events,
    ]);
    return planDay(
      DayContext(
        clock: ctx.clock,
        mizanDay: ctx.mizanDay,
        items: {
          ...ctx.items,
          for (final i in more)
            i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
        },
        events: ctx.events,
        seasons: ctx.seasons,
      ),
      s: S(lang),
      now: at(14, 12, 0),
    );
  }

  String key(String id, [int i = 0]) =>
      occurrenceKey(ItemRef.item(id), fixtureDay, i);

  /// [id]'s line and the period it is in.
  (DayPeriod, DayLine) find(DayPlan p, Object id) => [
    for (final period in p.periods)
      for (final l in period.lines)
        if (l.id == id) (period, l),
  ].single;

  PrayerDay pd() => fixtureClock.prayerDay(fixtureDay);
  LogEvent excused() => fixtureClock.stamp(
    id: 'excused',
    at: at(14, 5, 30),
    ref: const ItemRef.none(),
    kind: EventKind.stateStarted,
    payload: const {'type': 'excused'},
  );

  test('periods: Fajr, sunrise, Dhuhr, Asr, Maghrib, and the night as one', () {
    final p = planned();
    expect(p.periods.map((x) => x.id), [
      PrayerId.fajr,
      'sunrise',
      PrayerId.dhuhr,
      PrayerId.asr,
      PrayerId.maghrib,
      PrayerId.isha,
    ]);
    expect(p.periods.last.at, pd().start[PrayerId.isha]);
    // Every line sits in its period, in time order.
    for (final (i, period) in p.periods.indexed) {
      final end = i + 1 < p.periods.length
          ? p.periods[i + 1].at
          : pd().nextFajr;
      for (final (j, l) in period.lines.indexed) {
        expect(l.at.isBefore(period.at), isFalse, reason: '${l.id}');
        expect(l.at.isBefore(end), isTrue, reason: '${l.id}');
        if (j > 0) {
          expect(l.at.isBefore(period.lines[j - 1].at), isFalse);
        }
      }
    }
  });

  test('each item falls in the period between the prayers around it', () {
    final p = planned();
    for (final (id, period) in [
      (key('metformin'), 'sunrise'),
      (key('vitamin_d'), 'sunrise'),
      (key('quran'), PrayerId.asr),
      (key('doctor'), PrayerId.asr),
      (key('gym'), PrayerId.asr),
      (key('qiyam'), PrayerId.isha),
      (key('metformin', 1), PrayerId.isha),
    ]) {
      expect(find(p, id).$1.id, period, reason: id);
    }
    // A task at its own time, not its reminder an hour before.
    expect(find(p, key('doctor')).$2.at, at(14, 16, 30));
    // Anytime items are Today's list's, not the day's lines.
    for (final id in ['creatine', 'water', 'passport']) {
      expect(
        p.periods.expand((x) => x.lines).where((l) => l.id == key(id)),
        isEmpty,
      );
    }
  });

  test('Work is parted by Dhuhr and Asr: three pieces, a prayer between', () {
    final p = planned();
    final work = [
      for (final period in p.periods)
        for (final l in period.lines)
          if (l.kind == MizanKind.axiom) (period.id, l),
    ];
    expect(work.map((w) => w.$1), ['sunrise', PrayerId.dhuhr, PrayerId.asr]);
    expect(work.map((w) => const S(Lang.en).hm(w.$2.at)), [
      '07:00',
      '12:08',
      '15:07',
    ]);
    expect(work.map((w) => w.$2.until), [
      'until Dhuhr',
      'until Asr',
      'until 16:00',
    ]);
  });

  test('the night is one period, and after midnight is still this day', () {
    final p = planned(
      more: [habit('tahajjud', const FixedTiming(ClockRef(2, 0)))],
    );
    final (period, line) = find(p, key('tahajjud'));
    expect(period.id, PrayerId.isha);
    expect(line.at, at(15, 2, 0));
    final still = find(p, 'stillDay');
    expect(still.$1, period);
    expect(still.$2.name, 'Night, still Monday');
    expect(
      period.lines.indexOf(line),
      greaterThan(period.lines.indexOf(still.$2)),
    );
  });

  test("the chosen ends are named in their periods, Asr's and Isha's", () {
    final p = planned(), ar = planned(lang: Lang.ar);
    final asr = find(p, 'asrEnd'), isha = find(p, 'ishaEnd');
    expect(asr.$1.id, PrayerId.asr);
    expect(asr.$2.at, pd().asrChosenEnd);
    expect(asr.$2.name, "Asr's chosen time ends");
    expect(asr.$2.kind, isNull); // a quiet marker, not an item
    expect(isha.$1.id, PrayerId.isha);
    expect(isha.$2.at, pd().midnight);
    expect(find(ar, 'ishaEnd').$2.name, 'ينتهي وقت العشاء المختار');
    expect(p.chosenEnds, [pd().asrChosenEnd, pd().midnight]);
  });

  test('spans say where they end, in either language', () {
    final duha = habit(
      'duha',
      const WindowTiming(
        AnchorOffsetRef(SunriseAnchor(), Duration(minutes: 15)),
        AnchorOffsetRef(
          PrayerStartAnchor(PrayerId.dhuhr),
          Duration(minutes: -10),
        ),
      ),
    );
    final en = planned(more: [duha]), ar = planned(lang: Lang.ar, more: [duha]);
    expect(find(en, key('duha')).$1.id, 'sunrise');
    expect(find(en, key('duha')).$2.until, 'until 11:38');
    expect(find(ar, key('duha')).$2.until, 'حتى ١١:٣٨');
    expect(find(en, key('qiyam')).$2.until, 'until Fajr');
    expect(find(ar, key('qiyam')).$2.until, 'حتى الفجر');
    expect(find(en, key('vitamin_d')).$2.until, 'until 11:00');
    expect(find(en, key('metformin')).$2.until, isNull); // a moment, no span
  });

  test('on the road prayers combine; staying, the windows are a '
      "resident's", () {
    // An item after Dhuhr runs to the end of Dhuhr's window: Asr's start at
    // home, Maghrib's when Dhuhr and Asr combine.
    final rawatib = habit(
      'rawatib',
      const AfterEventTiming(PrayerStartAnchor(PrayerId.dhuhr)),
    );
    LogEvent trip(String mode) => fixtureClock.stamp(
      id: 'trip',
      at: at(14, 5, 30),
      ref: const ItemRef.none(),
      kind: EventKind.stateStarted,
      payload: {'type': 'travelling', 'travelMode': mode},
    );
    String? until(List<LogEvent> events) =>
        find(planned(more: [rawatib], events: events), key('rawatib')).$2.until;
    expect(until(const []), 'until Asr');
    expect(until([trip('staying')]), 'until Asr');
    expect(until([trip('road')]), 'until Maghrib');
    // The Dhuhr period holds it either way; Asr still parts the day.
    final road = planned(more: [rawatib], events: [trip('road')]);
    expect(find(road, key('rawatib')).$1.id, PrayerId.dhuhr);
    expect(road.periods.map((p) => p.id), contains(PrayerId.asr));
  });

  test('anytime occurrences are recorded for Today\'s list', () {
    final p = planned();
    expect(
      p.anytime,
      containsAll([key('creatine'), key('water'), key('passport')]),
    );
    expect(p.anytime, isNot(contains(key('doctor'))));
  });

  test('done lines are marked done', () {
    final p = planned(
      events: [
        fixtureClock.stamp(
          id: 'v',
          at: at(14, 9, 0),
          ref: const ItemRef.item('vitamin_d'),
          kind: EventKind.done,
          occurrenceKey: key('vitamin_d'),
        ),
      ],
    );
    expect(find(p, key('vitamin_d')).$2.done, isTrue);
    expect(find(p, key('doctor')).$2.done, isFalse);
  });

  test('an excused day: prayers are neutral, no chosen ends; work stays', () {
    final plain = planned(), p = planned(events: [excused()]);
    for (final period in plain.periods) {
      expect(period.neutral, isFalse);
    }
    for (final period in p.periods.where((x) => x.prayer != null)) {
      expect(period.neutral, isTrue, reason: '${period.id}');
    }
    expect(p.chosenEnds, isEmpty);
    expect(
      p.periods.expand((x) => x.lines).where((l) => l.id == 'asrEnd'),
      isEmpty,
    );
    // Work's gaps are a workplace fact: three pieces still.
    expect(
      p.periods.expand((x) => x.lines).where((l) => l.kind == MizanKind.axiom),
      hasLength(3),
    );
  });
}
