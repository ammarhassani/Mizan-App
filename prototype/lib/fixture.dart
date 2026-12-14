import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

/// The owner's Riyadh day. Never shipped; mirrors plan 01's owner fixture.
const fixtureDay = CivilDate(2026, 12, 14); // Monday
const _from = CivilDate(2026, 12, 1);

final fixtureClock = DayClock(
  const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
  PrayerSettings.defaults(method: CalcMethod.ummAlQura),
);

/// Set once at startup from the copied season JSON (see main.dart).
SeasonPack fixtureSeasons = const SeasonPack([]);

/// Set once at startup from the copied path JSON, by path id (see main.dart).
Map<String, PathDef> fixturePaths = const {};

/// The Quran habit is on the `quran_wird` path; its seeded history (14 pages)
/// puts today's first page on step 3 of 4, so the reward fact is a step.
final fixtureEnrollments = {
  'quran': const PathEnrollment(
    itemId: 'quran',
    pathId: 'quran_wird',
    contentVersion: 1,
    floor: 1,
    startedOn: CivilDate(2026, 12, 8),
  ),
};

Item _item(
  String id,
  String name,
  ItemKind kind,
  List<Timing> timings, {
  RepeatRule repeat = const DailyRepeat(),
  HabitClass? habitClass,
}) => Item(
  id: id,
  kind: kind,
  name: name,
  timings: timings,
  repeat: repeat,
  startDate: _from,
  habitClass: habitClass ?? (kind == ItemKind.habit ? HabitClass.life : null),
);

const _anytime = [AnytimeTiming(AnytimePeriod.day)];

final List<Item> fixtureItems = [
  _item('work', 'Work', ItemKind.axiom, const [
    WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
  ], repeat: const WeekdaysRepeat({1, 2, 3, 4})),
  _item('metformin', 'Metformin', ItemKind.intake, const [
    FixedTiming(ClockRef(8, 0)),
    FixedTiming(ClockRef(20, 0)),
  ]).copyWith(critical: true, details: const {'dose': 500, 'doseUnit': 'mg'}),
  _item('vitamin_d', 'Vitamin D', ItemKind.intake, const [
    WindowTiming(ClockRef(8, 0), ClockRef(11, 0)),
  ]),
  _item('creatine', 'Creatine', ItemKind.intake, _anytime),
  _item('water', 'Water', ItemKind.intake, _anytime).copyWith(
    amountType: AmountType.measure,
    unit: 'L',
    target: 3,
    quickAdds: const [0.25, 0.5],
  ),
  _item('protein', 'Protein shake', ItemKind.intake, const [
    AfterEventTiming(ItemDoneAnchor('gym')),
  ]),
  _item('gym', 'Gym', ItemKind.habit, const [
    AfterEventTiming(AxiomEndAnchor('work')),
  ]),
  _item(
    'quran',
    'Quran wird',
    ItemKind.habit,
    const [AfterEventTiming(PrayerStartAnchor(PrayerId.asr))],
    habitClass: HabitClass.worshipVoluntary,
  ).copyWith(tags: {kTagQuran}, details: const {'pathId': 'quran_wird'}),
  _item('qiyam', 'Qiyam', ItemKind.habit, const [
    AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
  ], habitClass: HabitClass.worshipVoluntary).copyWith(tags: {kTagNight}),
  _item(
    'doctor',
    'Doctor',
    ItemKind.task,
    const [FixedTiming(ClockRef(16, 30), duration: Duration(minutes: 45))],
    repeat: const OnceRepeat(fixtureDay),
  ).copyWith(reminderLead: const Duration(hours: 1)),
  _item(
    'passport',
    'Renew passport',
    ItemKind.task,
    _anytime,
    repeat: const OnceRepeat(fixtureDay),
  ),
  _item(
    'multivitamin',
    'مكمل فيتامينات متعدد للصباح مع الإفطار',
    ItemKind.intake,
    _anytime,
  ),
];

tz.TZDateTime _at(int day, int h, int m) =>
    tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, day, h, m);

/// Events present at the start of the day: the passport is picked, last
/// night's Metformin was taken, and a week of Quran pages (2+2+3+2+2+3).
List<LogEvent> fixtureSeedEvents() => [
  for (final (i, pages) in [2, 2, 3, 2, 2, 3].indexed)
    fixtureClock.stamp(
      id: 'seed-quran-$i',
      at: _at(8 + i, 15, 0),
      ref: const ItemRef.item('quran'),
      kind: EventKind.done,
      occurrenceKey: occurrenceKey(
        const ItemRef.item('quran'),
        CivilDate(2026, 12, 8 + i),
        0,
      ),
      amount: pages.toDouble(),
    ),
  fixtureClock.stamp(
    id: 'seed-metformin',
    at: _at(13, 20, 2),
    ref: const ItemRef.item('metformin'),
    kind: EventKind.taken,
    occurrenceKey: occurrenceKey(
      const ItemRef.item('metformin'),
      const CivilDate(2026, 12, 13),
      1,
    ),
  ),
  fixtureClock.stamp(
    id: 'seed-pick',
    at: _at(14, 6, 0),
    ref: const ItemRef.item('passport'),
    kind: EventKind.taskPicked,
  ),
];

/// Someone last seen three days ago: opens on welcome back (spec §6.2).
List<LogEvent> fixtureAwayEvents() => [
  fixtureClock.stamp(
    id: 'away',
    at: _at(11, 15, 0),
    ref: const ItemRef.item('quran'),
    kind: EventKind.done,
  ),
];

DayContext fixtureContext(
  tz.TZDateTime now,
  List<LogEvent> events, {
  DayClock? clock,
}) => DayContext(
  clock: clock ?? fixtureClock,
  mizanDay: fixtureClock.mizanDayOf(now),
  items: {
    for (final i in fixtureItems)
      i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
  },
  events: EffectiveEvents(events),
  seasons: fixtureSeasons,
);
