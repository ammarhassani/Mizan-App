import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/day/layout.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/strings.dart';
import 'package:mizan_prototype/tokens.dart';
import 'package:timezone/timezone.dart' as tz;

import 'now_screen_test.dart' show dot;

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

  /// The fixture day laid out, plus [more] items and [events].
  DayLayout laid({
    Lang lang = Lang.en,
    List<Item> more = const [],
    List<LogEvent> events = const [],
  }) {
    final ctx = fixtureContext(at(14, 12, 0), [
      ...fixtureSeedEvents(),
      ...events,
    ]);
    return layout(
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
      m: DayMetrics(MizanTokens.defaults(), 1),
      travelling: false,
    );
  }

  LaidRow row(DayLayout l, String id) => l.rows.singleWhere(
    (r) => r.id == occurrenceKey(ItemRef.item(id), fixtureDay, 0),
  );
  LaidRule prayer(DayLayout l, PrayerId p) =>
      l.rules.singleWhere((r) => r.prayer == p && !r.next);
  LaidRule marker(DayLayout l, String text) =>
      l.rules.singleWhere((r) => r.text == text);

  LogEvent excused() => fixtureClock.stamp(
    id: 'excused',
    at: at(14, 5, 30),
    ref: const ItemRef.none(),
    kind: EventKind.stateStarted,
    payload: const {'type': 'excused'},
  );

  test('after midnight is the end of this day, before next Fajr', () {
    final l = laid(
      more: [habit('tahajjud', const FixedTiming(ClockRef(2, 0)))],
    );
    final r = row(l, 'tahajjud');
    expect(r.at, at(15, 2, 0));
    expect(r.words, 'Fixed 02:00');
    expect(r.top, greaterThan(marker(l, 'Night, still Monday').y));
    expect(r.top, lessThan(l.rules.singleWhere((r) => r.next).y));
  });

  test('Qiyam after Isha runs until Fajr, under the Isha rule', () {
    final l = laid();
    final q = row(l, 'qiyam');
    expect(q.words, 'After Isha${dot}until Fajr');
    expect(row(laid(lang: Lang.ar), 'qiyam').words, 'بعد العشاء، حتى الفجر');
    expect(q.top, greaterThan(prayer(l, PrayerId.isha).y));
    expect(q.top, lessThan(marker(l, 'Night, still Monday').y));
    expect(row(l, 'gym').words, 'After Work${dot}until Fajr');
  });

  test('an anchored window (Duha) reads its resolved times', () {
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
    final l = laid(more: [duha]);
    final r = row(l, 'duha');
    expect(r.words, 'Window 06:44–11:38');
    expect(
      row(laid(lang: Lang.ar, more: [duha]), 'duha').words,
      'بين ٠٦:٤٤ و١١:٣٨',
    );
    expect(r.top, greaterThan(marker(l, 'Sunrise').y));
    expect(r.spanBottom, lessThan(prayer(l, PrayerId.dhuhr).y));
  });

  test('Window and Fixed words in Arabic, a task at its own time', () {
    final en = laid(), ar = laid(lang: Lang.ar);
    expect(row(en, 'vitamin_d').words, 'Window 08:00–11:00');
    expect(row(ar, 'vitamin_d').words, 'بين ٠٨:٠٠ و١١:٠٠');
    expect(row(en, 'metformin').words, 'Fixed 08:00');
    expect(row(ar, 'metformin').words, 'الساعة ٠٨:٠٠');
    expect(row(en, 'doctor').words, 'Fixed 16:30${dot}45 min');
    expect(row(ar, 'doctor').words, 'الساعة ١٦:٣٠ لمدة ٤٥ دقيقة');
    expect(row(en, 'doctor').at, at(14, 16, 30)); // not the 15:30 reminder
  });

  test('an excused day: prayers are neutral anchors; work gaps stay', () {
    final plain = laid(), l = laid(events: [excused()]);
    for (final p in PrayerId.values) {
      expect(prayer(plain, p).neutral, isFalse, reason: p.name);
      expect(prayer(l, p).neutral, isTrue, reason: p.name);
      expect(prayer(l, p).note, isNull, reason: 'no break note');
    }
    expect(prayer(plain, PrayerId.dhuhr).note, 'Break until 12:08');
    expect(l.blocks, hasLength(3));
    for (final (i, p) in [PrayerId.dhuhr, PrayerId.asr].indexed) {
      expect(l.blocks[i].bottom, lessThan(prayer(l, p).y));
      expect(l.blocks[i + 1].top, greaterThan(prayer(l, p).y));
    }
  });

  test('everything goes down the page in time order', () {
    final l = laid();
    final rows = [...l.rows]..sort((a, b) => a.at.compareTo(b.at));
    for (var i = 1; i < rows.length; i++) {
      expect(rows[i].top, greaterThanOrEqualTo(rows[i - 1].top));
    }
    final rules = [...l.rules]..sort((a, b) => a.at.compareTo(b.at));
    for (var i = 1; i < rules.length; i++) {
      expect(rules[i].y, greaterThan(rules[i - 1].y));
    }
    expect(l.y(at(14, 15, 30)), lessThan(l.y(at(14, 16, 0))));
  });
}
