import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:timezone/timezone.dart' as tz;

import '../core/civil_date.dart';
import '../core/location.dart';
import '../core/time_window.dart';
import '../model/anchor.dart';
import 'prayer_settings.dart';

final class PrayerDay {
  final CivilDate date;
  final Map<PrayerId, tz.TZDateTime> start;
  final tz.TZDateTime sunrise;
  final tz.TZDateTime nextFajr;

  /// Halfway from sunset to the next Fajr: the end of Isha (D1).
  final tz.TZDateTime midnight;

  /// When an object's shadow is twice its length (plus its noon shadow): the
  /// end of Asr's chosen time (D9). Null with Hanafi Asr, which starts there.
  final tz.TZDateTime? asrChosenEnd;
  final PrayerSettings settings;

  const PrayerDay({
    required this.date,
    required this.start,
    required this.sunrise,
    required this.nextFajr,
    required this.midnight,
    this.asrChosenEnd,
    required this.settings,
  });

  bool get isFriday => date.weekday == DateTime.friday;

  /// The prayer's whole time, from its start until the next prayer's start
  /// (Isha until Fajr). The card stays this long, because the prayer is
  /// still owed, and items anchored to the prayer follow it.
  TimeWindow fullWindow(PrayerId p, {bool travelling = false}) {
    final combine = travelling && settings.travelCombining;
    final s = start;
    return switch (p) {
      PrayerId.fajr => TimeWindow(s[PrayerId.fajr]!, sunrise),
      PrayerId.dhuhr when combine => TimeWindow(
        s[PrayerId.dhuhr]!,
        s[PrayerId.maghrib]!,
      ),
      PrayerId.asr when combine => TimeWindow(
        s[PrayerId.dhuhr]!,
        s[PrayerId.maghrib]!,
      ),
      PrayerId.dhuhr => TimeWindow(s[PrayerId.dhuhr]!, s[PrayerId.asr]!),
      PrayerId.asr => TimeWindow(s[PrayerId.asr]!, s[PrayerId.maghrib]!),
      PrayerId.maghrib when combine => TimeWindow(
        s[PrayerId.maghrib]!,
        nextFajr,
      ),
      PrayerId.isha when combine => TimeWindow(s[PrayerId.maghrib]!, nextFajr),
      PrayerId.maghrib => TimeWindow(s[PrayerId.maghrib]!, s[PrayerId.isha]!),
      PrayerId.isha => TimeWindow(s[PrayerId.isha]!, nextFajr),
    };
  }

  /// The prayer's chosen time: a prayer logged inside it is "within window";
  /// after it, a log counts as made up. Isha, alone or combined with
  /// Maghrib, ends at [midnight] (D1); Asr, alone or combined with Dhuhr, at
  /// [asrChosenEnd] when there is one (D9).
  TimeWindow window(PrayerId p, {bool travelling = false}) {
    final w = fullWindow(p, travelling: travelling);
    final combine = travelling && settings.travelCombining;
    final end = switch (p) {
      PrayerId.isha => midnight,
      PrayerId.maghrib when combine => midnight,
      PrayerId.asr => asrChosenEnd,
      PrayerId.dhuhr when combine => asrChosenEnd,
      _ => null,
    };
    return TimeWindow(w.start, end ?? w.end);
  }

  /// Times when voluntary prayer is disliked, sorted by start. The first ends
  /// when the sun is a spear's length up: half an hour after sunrise, the
  /// later of the two scholars' estimates (Ibn Uthaymeen, Nur 'ala ad-Darb
  /// tape 368; Ibn Baz, Majmu' 11/397 says a quarter of an hour; R5). Far
  /// north in winter the sun may not get there before zawal; then the first
  /// window runs up to the zawal window, so the three never overlap and
  /// none passes Dhuhr.
  List<TimeWindow> get dislikedTimes {
    final dhuhr = start[PrayerId.dhuhr]!;
    final zawal = dhuhr.subtract(const Duration(minutes: 10));
    final spear = sunrise.add(const Duration(minutes: 30));
    return [
      TimeWindow(start[PrayerId.fajr]!, spear.isBefore(zawal) ? spear : zawal),
      TimeWindow(zawal, dhuhr),
      TimeWindow(start[PrayerId.asr]!, start[PrayerId.maghrib]!),
    ];
  }
}

adhan.CalculationParameters _params(PrayerSettings s, adhan.Coordinates c) {
  final p = switch (s.method) {
    CalcMethod.ummAlQura => adhan.CalculationMethodParameters.ummAlQura(),
    CalcMethod.muslimWorldLeague =>
      adhan.CalculationMethodParameters.muslimWorldLeague(),
    CalcMethod.egyptian => adhan.CalculationMethodParameters.egyptian(),
    CalcMethod.karachi => adhan.CalculationMethodParameters.karachi(),
    CalcMethod.northAmerica => adhan.CalculationMethodParameters.northAmerica(),
    CalcMethod.moonsightingCommittee =>
      adhan.CalculationMethodParameters.moonsightingCommittee(),
    CalcMethod.dubai => adhan.CalculationMethodParameters.dubai(),
    CalcMethod.gulfRegion => adhan.CalculationMethodParameters.gulfRegion(),
    CalcMethod.kuwait => adhan.CalculationMethodParameters.kuwait(),
    CalcMethod.qatar => adhan.CalculationMethodParameters.qatar(),
    CalcMethod.singapore => adhan.CalculationMethodParameters.singapore(),
    CalcMethod.indonesian => adhan.CalculationMethodParameters.indonesian(),
    CalcMethod.turkiye => adhan.CalculationMethodParameters.turkiye(),
    CalcMethod.tehran => adhan.CalculationMethodParameters.tehran(),
    CalcMethod.jafari => adhan.CalculationMethodParameters.jafari(),
    CalcMethod.jordan => adhan.CalculationMethodParameters.jordan(),
    CalcMethod.morocco => adhan.CalculationMethodParameters.morocco(),
    CalcMethod.algerian => adhan.CalculationMethodParameters.algerian(),
    CalcMethod.tunisia => adhan.CalculationMethodParameters.tunisia(),
    CalcMethod.france => adhan.CalculationMethodParameters.france(),
    CalcMethod.russia => adhan.CalculationMethodParameters.russia(),
    CalcMethod.portugal => adhan.CalculationMethodParameters.portugal(),
  };
  p.madhab = s.asr == AsrMadhab.hanafi
      ? adhan.Madhab.hanafi
      : adhan.Madhab.shafi;
  // No sunrise/sunset inside the polar circle: borrow the nearest latitude
  // that has them (R78).
  p.polarCircleResolution = adhan.PolarCircleResolution.aqrabBalad;
  p.highLatitudeRule = switch (s.highLat) {
    HighLatRule.recommended => adhan.HighLatitudeRule.recommended(c),
    HighLatRule.middleOfTheNight => adhan.HighLatitudeRule.middleOfTheNight,
    HighLatRule.seventhOfTheNight => adhan.HighLatitudeRule.seventhOfTheNight,
    HighLatRule.twilightAngle => adhan.HighLatitudeRule.twilightAngle,
  };
  const map = {
    PrayerId.fajr: adhan.Prayer.fajr,
    PrayerId.dhuhr: adhan.Prayer.dhuhr,
    PrayerId.asr: adhan.Prayer.asr,
    PrayerId.maghrib: adhan.Prayer.maghrib,
    PrayerId.isha: adhan.Prayer.isha,
  };
  for (final e in s.adjustments.entries) {
    p.adjustments[map[e.key]!] = e.value;
  }
  return p;
}

/// Times for [date], or null when they are not strictly ordered.
PrayerDay? _tryDay(
  CivilDate date,
  double lat,
  GeoLocation loc,
  PrayerSettings s,
) {
  final coords = adhan.Coordinates(lat, loc.lng);
  final zone = loc.zone;
  adhan.PrayerTimes times(CivilDate d) => adhan.PrayerTimes(
    coordinates: coords,
    date: DateTime(d.year, d.month, d.day),
    calculationParameters: _params(s, coords),
    precision: false,
  );
  tz.TZDateTime conv(DateTime t) => tz.TZDateTime.from(t.toUtc(), zone);

  final t = times(date);
  final next = times(date.addDays(1));
  final fajr = conv(t.fajr);
  final sunrise = conv(t.sunrise);
  final dhuhr = conv(t.dhuhr);
  final asr = conv(t.asr);
  final maghrib = conv(t.maghrib);
  final isha = conv(t.isha);
  final nextFajr = conv(next.fajr);
  final seq = [fajr, sunrise, dhuhr, asr, maghrib, isha, nextFajr];
  for (var i = 1; i < seq.length; i++) {
    if (!seq[i - 1].isBefore(seq[i])) return null;
  }
  final sunset = conv(t.sunset);
  final mid = sunset.add(nextFajr.difference(sunset) ~/ 2);
  // Twice the shadow is where Hanafi Asr starts (D9): the method's own
  // adjustments apply, the user's minute offsets do not.
  final twice = s.asr == AsrMadhab.shafii
      ? conv(
          adhan.PrayerTimes(
            coordinates: coords,
            date: DateTime(date.year, date.month, date.day),
            calculationParameters: _params(
              s.copyWith(adjustments: const {}),
              coords,
            )..madhab = adhan.Madhab.hanafi,
            precision: false,
          ).asr,
        )
      : null;
  return PrayerDay(
    date: date,
    start: {
      PrayerId.fajr: fajr,
      PrayerId.dhuhr: dhuhr,
      PrayerId.asr: asr,
      PrayerId.maghrib: maghrib,
      PrayerId.isha: isha,
    },
    sunrise: sunrise,
    nextFajr: nextFajr,
    // ponytail: where a high-latitude rule puts Isha at or past midnight,
    // Isha keeps its whole time to Fajr rather than an empty window.
    midnight: mid.isAfter(isha) && mid.isBefore(nextFajr) ? mid : nextFajr,
    asrChosenEnd: twice != null && twice.isAfter(asr) && twice.isBefore(maghrib)
        ? twice
        : null,
    settings: s,
  );
}

/// Prayer times for [date]. Near the poles the sun can barely rise and the
/// computed times come out unordered; then the latitude is stepped 1 degree
/// toward +-65 (same longitude, date, zone and settings) until they order,
/// like aqrabBalad but by nearest latitude. If 65 is reached and still
/// unordered, keep stepping toward 0. Deterministic; the throw is unreachable
/// in practice.
PrayerDay computePrayerDay(CivilDate date, GeoLocation loc, PrayerSettings s) {
  final sign = loc.lat < 0 ? -1.0 : 1.0;
  final a = loc.lat.abs();
  final toward65 = a > 65 ? -1 : 1;
  final lats = <double>[
    for (var x = a; toward65 > 0 ? x < 65 : x > 65; x += toward65) x,
    for (var x = 65.0; x >= 0; x--) x,
  ];
  for (final x in lats) {
    final day = _tryDay(date, sign * x, loc, s);
    if (day != null) return day;
  }
  throw StateError('Unordered prayer times on ${date.toIso()} at ${loc.lat}');
}
