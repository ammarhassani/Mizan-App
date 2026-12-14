import 'dart:convert';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

Item base({
  ItemKind kind = ItemKind.task,
  List<Timing>? timings,
  RepeatRule repeat = const DailyRepeat(),
  bool critical = false,
  HabitClass? habitClass,
  AmountType amountType = AmountType.tick,
  String? unit,
  double? target,
}) => Item(
  id: 'a',
  kind: kind,
  name: 'A',
  timings: timings ?? const [AnytimeTiming(AnytimePeriod.day)],
  repeat: repeat,
  startDate: const CivilDate(2026, 1, 10),
  critical: critical,
  habitClass: habitClass,
  amountType: amountType,
  unit: unit,
  target: target,
);

void main() {
  test('same-day revisions: the last given wins (stable sort)', () {
    const day = CivilDate(2026, 3, 1);
    final revs = [
      for (var i = 0; i < 100; i++)
        ItemRevision(day, base().copyWith(name: 'r$i')),
    ];
    final h = ItemHistory('a', revs);
    expect(h.at(day)!.name, 'r99');
    expect(h.latest.name, 'r99');
    expect(
      [for (final r in h.revisions) r.item.name],
      [for (var i = 0; i < 100; i++) 'r$i'],
    );
  });

  const anchors = <AnchorRef>[
    PrayerStartAnchor(PrayerId.fajr),
    PrayerEndAnchor(PrayerId.isha),
    SunriseAnchor(),
    AxiomStartAnchor('work'),
    AxiomEndAnchor('work'),
    ItemDoneAnchor('x'),
  ];
  const times = <TimeRef>[
    ClockRef(9, 30),
    AnchorOffsetRef(PrayerStartAnchor(PrayerId.dhuhr), Duration(minutes: -15)),
  ];
  final timings = <Timing>[
    const AnytimeTiming(AnytimePeriod.week),
    const FixedTiming(ClockRef(8, 0)),
    const FixedTiming(ClockRef(8, 0), duration: Duration(minutes: 45)),
    const WindowTiming(
      ClockRef(9, 0),
      AnchorOffsetRef(SunriseAnchor(), Duration(hours: 1)),
    ),
    const AfterEventTiming(PrayerEndAnchor(PrayerId.asr)),
    const AfterEventTiming(
      ItemDoneAnchor('x'),
      offset: Duration(minutes: 30),
      deadline: ClockRef(22, 0),
    ),
  ];
  final repeats = <RepeatRule>[
    const OnceRepeat(CivilDate(2026, 3, 4)),
    const DailyRepeat(),
    const WeekdaysRepeat({5, 1, 3}),
    const TimesPerRepeat(3, RepeatPeriod.week),
    const EveryNDaysRepeat(2),
    const MonthlyGregorianRepeat(31),
    const MonthlyHijriRepeat({30}),
    const MonthlyHijriRepeat({13, 14, 15}),
    const LinkedRepeat('x'),
  ];

  group('json round trip', () {
    test('anchors', () {
      for (final a in anchors) {
        expect(AnchorRef.fromJson(a.toJson()), a);
      }
    });
    test('time refs', () {
      for (final t in times) {
        expect(TimeRef.fromJson(t.toJson()), t);
      }
    });
    test('timings', () {
      for (final t in timings) {
        expect(Timing.fromJson(t.toJson()), t);
      }
    });
    test('repeats', () {
      for (final r in repeats) {
        expect(RepeatRule.fromJson(r.toJson()), r);
      }
    });
    test('through a JSON string: every timing and repeat (R85)', () {
      final all = <Timing>[
        ...timings,
        const AnytimeTiming(AnytimePeriod.day),
        const AnytimeTiming(AnytimePeriod.month),
        for (final t in times) FixedTiming(t),
        const WindowTiming(
          AnchorOffsetRef(PrayerStartAnchor(PrayerId.isha), Duration.zero),
          AnchorOffsetRef(PrayerEndAnchor(PrayerId.fajr), Duration(hours: -1)),
        ),
        for (final a in anchors)
          AfterEventTiming(
            a,
            offset: const Duration(minutes: 5),
            deadline: const AnchorOffsetRef(
              AxiomEndAnchor('work'),
              Duration(minutes: 30),
            ),
          ),
      ];
      for (final t in all) {
        for (final r in [
          ...repeats,
          const TimesPerRepeat(2, RepeatPeriod.month),
        ]) {
          final item = base(timings: [t], repeat: r);
          final back = Item.fromJson(
            jsonDecode(jsonEncode(item.toJson())) as Map<String, Object?>,
          );
          expect(back, item, reason: '$t $r');
          expect(back.hashCode, item.hashCode);
        }
      }
    });
    test('unknown type throws', () {
      expect(() => Timing.fromJson({'type': 'nope'}), throwsFormatException);
      expect(
        () => RepeatRule.fromJson({'type': 'nope'}),
        throwsFormatException,
      );
      expect(() => AnchorRef.fromJson({'type': 'nope'}), throwsFormatException);
      expect(() => TimeRef.fromJson({'type': 'nope'}), throwsFormatException);
    });
    test('full item, every field set and defaults', () {
      final full = Item(
        id: 'i',
        kind: ItemKind.habit,
        name: 'Quran',
        icon: 'book',
        timings: timings.skip(1).toList(),
        repeat: const WeekdaysRepeat({1, 2}),
        startDate: const CivilDate(2026, 1, 1),
        endDate: const CivilDate(2026, 12, 31),
        amountType: AmountType.measure,
        unit: 'pages',
        target: 5,
        quickAdds: const [1, 2.5],
        critical: false,
        habitClass: HabitClass.worshipVoluntary,
        deadline: const CivilDate(2026, 6, 1),
        reminderLead: const Duration(minutes: 10),
        allowedDuring: const {'work', 'sleep'},
        tags: const {kTagQuran, kTagNight},
        mode: ItemMode.paused,
        archived: true,
        showNameOnLockScreen: true,
        details: const {
          'k': 1,
          'l': [1, 2],
        },
      );
      expect(Item.fromJson(full.toJson()), full);
      expect(Item.fromJson(full.toJson()).toJson(), full.toJson());
      final viaString = Item.fromJson(
        jsonDecode(jsonEncode(full.toJson())) as Map<String, Object?>,
      );
      expect(viaString, full);
      expect(viaString.hashCode, full.hashCode);
      final min = base();
      expect(Item.fromJson(min.toJson()), min);
      expect(min.copyWith(name: 'B').name, 'B');
      expect(min.copyWith(name: 'B').id, 'a');
    });
  });

  group('validate', () {
    test('baseline valid', () => expect(base().validate(), isEmpty));
    test(
      '1 timings empty',
      () => expect(base(timings: []).validate(), hasLength(1)),
    );
    test('1 anytime not alone', () {
      expect(
        base(
          timings: const [
            AnytimeTiming(AnytimePeriod.day),
            FixedTiming(ClockRef(8, 0)),
          ],
        ).validate(),
        hasLength(1),
      );
    });
    test('2 critical only intake', () {
      expect(base(critical: true).validate(), hasLength(1));
      expect(base(kind: ItemKind.intake, critical: true).validate(), isEmpty);
    });
    test('3 habitClass iff habit', () {
      expect(base(habitClass: HabitClass.life).validate(), hasLength(1));
      expect(base(kind: ItemKind.habit).validate(), hasLength(1));
      expect(
        base(kind: ItemKind.habit, habitClass: HabitClass.life).validate(),
        isEmpty,
      );
    });
    test('4 axiom timings', () {
      expect(base(kind: ItemKind.axiom).validate(), hasLength(1));
      expect(
        base(
          kind: ItemKind.axiom,
          timings: const [FixedTiming(ClockRef(8, 0))],
        ).validate(),
        hasLength(1),
      );
      expect(
        base(
          kind: ItemKind.axiom,
          timings: const [
            FixedTiming(ClockRef(8, 0), duration: Duration(hours: 1)),
            WindowTiming(ClockRef(8, 0), ClockRef(9, 0)),
          ],
        ).validate(),
        isEmpty,
      );
    });
    test('5 ItemDoneAnchor placement', () {
      expect(
        base(timings: const [AfterEventTiming(ItemDoneAnchor('x'))]).validate(),
        isEmpty,
      );
      expect(
        base(timings: const [AfterEventTiming(ItemDoneAnchor('a'))]).validate(),
        hasLength(1),
      );
      expect(
        base(
          timings: const [
            FixedTiming(AnchorOffsetRef(ItemDoneAnchor('x'), Duration.zero)),
          ],
        ).validate(),
        hasLength(1),
      );
      expect(
        base(
          timings: const [
            WindowTiming(
              ClockRef(1, 0),
              AnchorOffsetRef(ItemDoneAnchor('x'), Duration.zero),
            ),
          ],
        ).validate(),
        hasLength(1),
      );
      expect(
        base(
          timings: const [
            AfterEventTiming(
              SunriseAnchor(),
              deadline: AnchorOffsetRef(ItemDoneAnchor('x'), Duration.zero),
            ),
          ],
        ).validate(),
        hasLength(1),
      );
    });
    test('6 measure needs unit; target > 0', () {
      expect(base(amountType: AmountType.measure).validate(), hasLength(1));
      expect(
        base(amountType: AmountType.measure, unit: 'ml').validate(),
        isEmpty,
      );
      expect(base(target: 0).validate(), hasLength(1));
    });
    test('7 repeat rules', () {
      expect(
        base(repeat: const OnceRepeat(CivilDate(2026, 1, 9))).validate(),
        hasLength(1),
      );
      expect(
        base(repeat: const OnceRepeat(CivilDate(2026, 1, 10))).validate(),
        isEmpty,
      );
      expect(base(repeat: const EveryNDaysRepeat(0)).validate(), hasLength(1));
      expect(
        base(repeat: const TimesPerRepeat(0, RepeatPeriod.week)).validate(),
        hasLength(1),
      );
      expect(base(repeat: const WeekdaysRepeat({})).validate(), hasLength(1));
      expect(
        base(repeat: const MonthlyGregorianRepeat(32)).validate(),
        hasLength(1),
      );
      expect(
        base(repeat: const MonthlyGregorianRepeat(0)).validate(),
        hasLength(1),
      );
      expect(
        base(repeat: const MonthlyHijriRepeat({31})).validate(),
        hasLength(1),
      );
      expect(base(repeat: const MonthlyHijriRepeat({30})).validate(), isEmpty);
      expect(base(repeat: const MonthlyHijriRepeat(<int>{})).validate(), [
        'hijri days must not be empty',
      ]);
      expect(base(repeat: const MonthlyHijriRepeat({13, 31})).validate(), [
        'hijri day must be 1..30',
      ]);
    });

    test('a legacy single Hijri day still parses (R15)', () {
      expect(
        RepeatRule.fromJson({'type': 'monthlyHijri', 'day': 13}),
        const MonthlyHijriRepeat({13}),
      );
      expect(const MonthlyHijriRepeat({15, 13, 14}).toJson(), {
        'type': 'monthlyHijri',
        'days': [13, 14, 15],
      });
    });
  });

  group('ItemHistory', () {
    final v1 = base();
    final v2 = v1.copyWith(name: 'B');
    final h = ItemHistory('a', [
      ItemRevision(const CivilDate(2026, 3, 1), v2),
      ItemRevision(const CivilDate(2026, 1, 1), v1),
    ]);
    test('at', () {
      expect(h.at(const CivilDate(2025, 12, 31)), isNull);
      expect(h.at(const CivilDate(2026, 1, 1)), v1);
      expect(h.at(const CivilDate(2026, 2, 28)), v1);
      expect(h.at(const CivilDate(2026, 3, 1)), v2);
      expect(h.at(const CivilDate(2027, 1, 1)), v2);
      expect(h.latest, v2);
    });
    test(
      'empty rejected',
      () => expect(() => ItemHistory('a', []), throwsArgumentError),
    );
  });
}
