import 'package:mizan_engine/mizan_engine.dart';

const riyadh = GeoLocation(24.7136, 46.6753, 'Asia/Riyadh');

/// Inside the Arctic Circle: polar night in December (the sun up less than
/// an hour before Dhuhr), midnight sun in June.
const tromso = GeoLocation(69.6492, 18.9553, 'Europe/Oslo');

/// Every way [items] break a worship guard on each Mizan day of Hijri years
/// 1448–1449 [at] a place (default Riyadh, Umm al-Qura); empty means clean.
/// Each occurrence is judged by [occurrenceCheck].
List<String> yearCheck(
  List<ItemHistory> items, {
  GeoLocation at = riyadh,
  PrayerSettings? settings,
}) {
  initEngineTimeZones();
  final clock = DayClock(
    at,
    settings ?? PrayerSettings.defaults(method: CalcMethod.ummAlQura),
  );
  final byId = {for (final h in items) h.id: h};
  final events = EffectiveEvents(const []);
  final end = civilOf(const HijriDate(1450, 1, 1));
  return [
    for (
      var d = civilOf(const HijriDate(1448, 1, 1));
      d.compareTo(end) < 0;
      d = d.addDays(1)
    )
      for (final o in expandOccurrences(
        d,
        items: items,
        clock: clock,
        events: events,
        weekStart: clock.settings.weekStart,
      ))
        ...occurrenceCheck(clock, d, byId[o.ref.id]!.at(d)!, o),
  ];
}

/// The worship guards occurrence [o] of [item] on Mizan day [d] breaks.
///
/// A `prayer`-tagged (voluntary prayer) occurrence must be timed and start
/// outside `PrayerDay.dislikedTimes` (Bukhari 586, Muslim 831), except a
/// [kTagFajrSunnah] one in [Fajr, sunrise).
///
/// A `fast`-tagged occurrence must not serve a fast on a day [fastForbidden]
/// marks (Eid, Tashriq), nor, for this user with no fasting history, one
/// from 16 Sha'ban (D5), nor a voluntary one in Ramadan unless tagged
/// [kTagRamadan]. The fast it serves: the next day's if it starts in the
/// night's second half (from `PrayerDay.midnight`, so suhoor), else [d]'s.
/// ponytail: exact wherever the night (sunset to Fajr) is over an hour long,
/// so suhoor's half hour falls after midnight: Riyadh all year, Tromsø in
/// the months that hold Ramadan, the Eids and 16 Sha'ban in 1448–1449. A
/// shorter night would misjudge a suhoor; judge by the timing's anchor then.
List<String> occurrenceCheck(
  DayClock clock,
  CivilDate d,
  Item item,
  Occurrence o,
) {
  final pd = clock.prayerDay(d);
  final at = '${item.id} on ${d.toIso()} (${clock.hijriDaytime(d).toIso()})';
  final s = o.start;
  final out = <String>[];
  if (item.tags.contains(kTagFast)) {
    final fast = clock.hijriDaytime(
      s != null && !s.isBefore(pd.midnight) ? d.addDays(1) : d,
    );
    if (fastForbidden(fast)) out.add('$at: a fast on a forbidden day');
    if (fast.month == 8 && fast.day >= 16) {
      out.add('$at: a fast from 16 Sha\'ban with no fasting history');
    }
    if (fast.isRamadan &&
        item.habitClass == HabitClass.worshipVoluntary &&
        !item.tags.contains(kTagRamadan)) {
      out.add('$at: a voluntary fast in Ramadan');
    }
  }
  if (item.tags.contains(kTagPrayer)) {
    // A Mizan day runs Fajr to Fajr, so its night can reach the next civil
    // day's windows.
    final disliked = [
      ...pd.dislikedTimes,
      ...clock.prayerDay(d.addDays(1)).dislikedTimes,
    ];
    final dawn = TimeWindow(pd.start[PrayerId.fajr]!, pd.sunrise);
    if (s == null) {
      out.add('$at: an untimed voluntary prayer');
    } else if (disliked.any((w) => w.contains(s)) &&
        !(item.tags.contains(kTagFajrSunnah) && dawn.contains(s))) {
      out.add('$at: a voluntary prayer starting at $s, a disliked time');
    }
  }
  return out;
}
