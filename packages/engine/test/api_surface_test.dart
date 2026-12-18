import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

// Compile-level check: everything plans 02-03 consume comes from the barrel.
void main() {
  test('public surface is exported', () {
    final refs = <Object>[
      CivilDate.new,
      HijriDate.new,
      hijriOf,
      GeoLocation.new,
      initEngineTimeZones,
      PrayerSettings.defaults,
      CalcMethod.values,
      computePrayerDay,
      DayClock.new,
      Item.new,
      ItemHistory.new,
      ItemRevision.new,
      LogEvent.new,
      EventKind.values,
      ItemRef.item,
      EffectiveEvents.new,
      expandOccurrences,
      axiomDayFor,
      statePeriodsFrom,
      consistencyFor,
      PathDef.new,
      PresetPack.fromJson,
      CopyPack.fromJson,
      PathEnrollment.new,
      pathProgress,
      SeasonPack.new,
      seasonCardsFor,
      khatmaPlan,
      KhatmaPlan.new,
      DayContext.new,
      buildNowQueue,
      NowQueue.new,
      rewardFactFor,
      planNotifications,
      NotificationPrefs.new,
      kTagFajrSunnah,
      // Plan 04, Task 1.
      dayReview,
      DayReview.new,
      MakeUp.new,
      NowCard.of,
      EventKind.moved,
      kMuhasabahDelay,
      // Plan 04, Task 15.
      hijriMonthRecap,
      consistencyUnits,
      // Plan 06, Task 11.
      intakeConsistency,
      taskDones,
      anchorDone,
      unitOf,
    ];
    expect(refs, everyElement(isNotNull));
  });
}
