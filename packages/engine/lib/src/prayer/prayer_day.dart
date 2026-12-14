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
  final PrayerSettings settings;

  const PrayerDay({
    required this.date,
    required this.start,
    required this.sunrise,
    required this.nextFajr,
    required this.settings,
  });

  bool get isFriday => date.weekday == DateTime.friday;

  /// A prayer is valid from its start until the next prayer's start.
  TimeWindow window(PrayerId p, {bool travelling = false}) {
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

  /// Times when voluntary prayer is disliked, sorted by start.
  List<TimeWindow> get dislikedTimes {
    final dhuhr = start[PrayerId.dhuhr]!;
    return [
      TimeWindow(
        start[PrayerId.fajr]!,
        sunrise.add(const Duration(minutes: 15)),
      ),
      TimeWindow(dhuhr.subtract(const Duration(minutes: 10)), dhuhr),
      TimeWindow(start[PrayerId.asr]!, start[PrayerId.maghrib]!),
    ]..sort((a, b) => a.start.compareTo(b.start));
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

PrayerDay computePrayerDay(CivilDate date, GeoLocation loc, PrayerSettings s) {
  final coords = adhan.Coordinates(loc.lat, loc.lng);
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
    if (!seq[i - 1].isBefore(seq[i])) {
      throw StateError('Unordered prayer times on ${date.toIso()}: $seq');
    }
  }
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
    settings: s,
  );
}
