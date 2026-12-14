import 'package:mizan_engine/mizan_engine.dart';

/// The two rak'ahs of Fajr: prayed after dawn, before the obligatory prayer
/// (Muslim 723), the one voluntary prayer allowed in [Fajr, sunrise) (R8).
const kTagFajrSunnah = 'fajr_sunnah';

/// Every way [items] break a worship guard on each Mizan day of Hijri years
/// 1448–1449 in Riyadh (Umm al-Qura); empty means clean. A `prayer`-tagged
/// (voluntary prayer) occurrence must start outside `PrayerDay.dislikedTimes`
/// (Bukhari 586, Muslim 831), except a [kTagFajrSunnah] one in [Fajr,
/// sunrise), and never be untimed; a `fast`-tagged occurrence must not serve
/// a fast on a day [fastForbidden] marks (Eid, Tashriq), nor, for this user
/// with no fasting history, one from 16 Sha'ban (D5). One starting after
/// midnight (suhoor) serves that civil day's fast: in Riyadh, Fajr is always
/// more than half an hour after midnight.
List<String> yearCheck(List<ItemHistory> items) {
  initEngineTimeZones();
  final clock = DayClock(
    const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
    PrayerSettings.defaults(method: CalcMethod.ummAlQura),
  );
  final byId = {for (final h in items) h.id: h};
  final events = EffectiveEvents(const []);
  final end = civilOf(const HijriDate(1450, 1, 1));
  final out = <String>[];
  for (
    var d = civilOf(const HijriDate(1448, 1, 1));
    d.compareTo(end) < 0;
    d = d.addDays(1)
  ) {
    final hijri = clock.hijriDaytime(d);
    final pd = clock.prayerDay(d);
    final dawn = TimeWindow(pd.start[PrayerId.fajr]!, pd.sunrise);
    // A Mizan day runs Fajr to Fajr, so its night can reach the next civil
    // day's windows.
    final disliked = [
      ...pd.dislikedTimes,
      ...clock.prayerDay(d.addDays(1)).dislikedTimes,
    ];
    for (final o in expandOccurrences(
      d,
      items: items,
      clock: clock,
      events: events,
      weekStart: clock.settings.weekStart,
    )) {
      final item = byId[o.ref.id]!.at(d)!;
      final at = '${item.id} on ${d.toIso()} (${hijri.toIso()})';
      final s = o.start;
      if (item.tags.contains(kTagFast)) {
        final fast = clock.hijriDaytime(
          s == null ? d : CivilDate(s.year, s.month, s.day),
        );
        if (fastForbidden(fast)) out.add('$at: a fast on a forbidden day');
        if (fast.month == 8 && fast.day >= 16) {
          out.add('$at: a fast from 16 Sha\'ban with no fasting history');
        }
      }
      if (!item.tags.contains(kTagPrayer)) continue;
      if (s == null) {
        out.add('$at: an untimed voluntary prayer');
      } else if (disliked.any((w) => w.contains(s)) &&
          !(item.tags.contains(kTagFajrSunnah) && dawn.contains(s))) {
        out.add('$at: a voluntary prayer starting at $s, a disliked time');
      }
    }
  }
  return out;
}
