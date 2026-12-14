import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

void expectNear(tz.TZDateTime actual, String hhmm, {int tol = 2}) {
  final p = hhmm.split(':').map(int.parse).toList();
  final exp = tz.TZDateTime(
    actual.location,
    actual.year,
    actual.month,
    actual.day,
    p[0],
    p[1],
  );
  expect(
    actual.difference(exp).inMinutes.abs(),
    lessThanOrEqualTo(tol),
    reason: 'got $actual expected $hhmm',
  );
}

void main() {
  initEngineTimeZones();
  const d = CivilDate(2026, 12, 14);

  final cities = <String, (GeoLocation, CalcMethod, List<String>)>{
    'Riyadh': (
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      CalcMethod.ummAlQura,
      ['05:06', '06:29', '11:48', '14:47', '17:06', '18:36'],
    ),
    'Dubai': (
      const GeoLocation(25.2048, 55.2708, 'Asia/Dubai'),
      CalcMethod.dubai,
      ['05:33', '06:56', '12:16', '15:12', '17:34', '18:54'],
    ),
    'Cairo': (
      const GeoLocation(30.0444, 31.2357, 'Africa/Cairo'),
      CalcMethod.egyptian,
      ['05:10', '06:43', '11:50', '14:38', '16:57', '18:20'],
    ),
    'New York': (
      const GeoLocation(40.7128, -74.0060, 'America/New_York'),
      CalcMethod.northAmerica,
      ['05:50', '07:12', '11:51', '14:12', '16:29', '17:51'],
    ),
  };

  for (final e in cities.entries) {
    test('${e.key} reference times', () {
      final (loc, m, r) = e.value;
      final day = computePrayerDay(d, loc, PrayerSettings.defaults(method: m));
      expectNear(day.start[PrayerId.fajr]!, r[0]);
      // adhan_dart's Dubai method shifts sunrise by -3 min (methodAdjustments).
      expectNear(day.sunrise, r[1], tol: e.key == 'Dubai' ? 3 : 2);
      expectNear(day.start[PrayerId.dhuhr]!, r[2]);
      expectNear(day.start[PrayerId.asr]!, r[3]);
      expectNear(day.start[PrayerId.maghrib]!, r[4]);
      expectNear(day.start[PrayerId.isha]!, r[5]);
    });
  }

  const riyadh = GeoLocation(24.7136, 46.6753, 'Asia/Riyadh');
  final base = PrayerSettings.defaults(method: CalcMethod.ummAlQura);
  final day = computePrayerDay(d, riyadh, base);

  test('Hanafi Asr and travelCombining default', () {
    final s = base.copyWith(asr: AsrMadhab.hanafi);
    expect(s.travelCombining, isFalse);
    expect(
      base
          .copyWith(asr: AsrMadhab.hanafi, travelCombining: true)
          .travelCombining,
      isTrue,
    );
    expectNear(computePrayerDay(d, riyadh, s).start[PrayerId.asr]!, '15:31');
  });

  test('windows', () {
    expect(day.window(PrayerId.isha).end, day.midnight);
    expect(day.fullWindow(PrayerId.isha).end, day.nextFajr);
    expect(day.window(PrayerId.fajr).end, day.sunrise);
    expect(day.window(PrayerId.dhuhr).end, day.start[PrayerId.asr]);
    expect(day.window(PrayerId.maghrib).end, day.start[PrayerId.isha]);
    expect(day.isFriday, isFalse); // 2026-12-14 is a Monday
    expect(
      computePrayerDay(const CivilDate(2026, 12, 18), riyadh, base).isFriday,
      isTrue,
    );
  });

  test('travelling combines', () {
    final dhuhr = day.start[PrayerId.dhuhr]!,
        mag = day.start[PrayerId.maghrib]!,
        chosen = day.asrChosenEnd!;
    expect(
      day.window(PrayerId.dhuhr, travelling: true),
      TimeWindow(dhuhr, chosen),
    );
    expect(
      day.window(PrayerId.asr, travelling: true),
      TimeWindow(dhuhr, chosen),
    );
    expect(
      day.fullWindow(PrayerId.asr, travelling: true),
      TimeWindow(dhuhr, mag),
    );
    expect(
      day.window(PrayerId.maghrib, travelling: true),
      TimeWindow(mag, day.midnight),
    );
    expect(
      day.window(PrayerId.isha, travelling: true),
      TimeWindow(mag, day.midnight),
    );
    expect(
      day.fullWindow(PrayerId.isha, travelling: true),
      TimeWindow(mag, day.nextFajr),
    );
    final hanafi = computePrayerDay(
      d,
      riyadh,
      base.copyWith(asr: AsrMadhab.hanafi),
    );
    expect(
      hanafi.window(PrayerId.asr, travelling: true),
      hanafi.window(PrayerId.asr),
    );
  });

  test('Asr\'s chosen time ends at twice the shadow (D9)', () {
    final hanafi = computePrayerDay(
      d,
      riyadh,
      base.copyWith(asr: AsrMadhab.hanafi),
    );
    final asr = day.start[PrayerId.asr]!, mag = day.start[PrayerId.maghrib]!;
    expect(day.asrChosenEnd, hanafi.start[PrayerId.asr]);
    expectNear(day.asrChosenEnd!, '15:31');
    expect(day.window(PrayerId.asr), TimeWindow(asr, day.asrChosenEnd!));
    // Still owed until Maghrib.
    expect(day.fullWindow(PrayerId.asr), TimeWindow(asr, mag));
    // Hanafi Asr starts at twice the shadow: no chosen end, runs to Maghrib.
    expect(hanafi.asrChosenEnd, isNull);
    expect(
      hanafi.window(PrayerId.asr),
      TimeWindow(hanafi.start[PrayerId.asr]!, mag),
    );
  });

  test('the user\'s Asr offset moves Asr, not twice the shadow (D9)', () {
    final moved = computePrayerDay(
      d,
      riyadh,
      base.copyWith(adjustments: {PrayerId.asr: 10}),
    );
    expect(
      moved.start[PrayerId.asr]!.difference(day.start[PrayerId.asr]!),
      const Duration(minutes: 10),
    );
    expect(moved.asrChosenEnd, day.asrChosenEnd);
    // The method's own adjustments still apply (Dubai: Asr +3).
    const dubaiLoc = GeoLocation(25.2048, 55.2708, 'Asia/Dubai');
    final dubai = PrayerSettings.defaults(method: CalcMethod.dubai);
    expect(
      computePrayerDay(d, dubaiLoc, dubai).asrChosenEnd,
      computePrayerDay(
        d,
        dubaiLoc,
        dubai.copyWith(asr: AsrMadhab.hanafi),
      ).start[PrayerId.asr],
    );
  });

  test('Isha past the midpoint (high latitude) keeps its time to Fajr', () {
    // Reykjavik, midsummer, Umm al-Qura: Isha is 90 min after a sunset
    // just after midnight, later than halfway to the next Fajr.
    final p = computePrayerDay(
      const CivilDate(2027, 6, 21),
      const GeoLocation(64.1466, -21.9426, 'Atlantic/Reykjavik'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    final mag = p.start[PrayerId.maghrib]!, isha = p.start[PrayerId.isha]!;
    expect(mag.add(p.nextFajr.difference(mag) ~/ 2).isBefore(isha), isTrue);
    expect(p.midnight, p.nextFajr);
    expect(p.window(PrayerId.isha), p.fullWindow(PrayerId.isha));
  });

  test('midnight can fall after 00:00 (London, 21 June)', () {
    const london = GeoLocation(51.5074, -0.1278, 'Europe/London');
    final clock = DayClock(
      london,
      PrayerSettings.defaults(method: CalcMethod.muslimWorldLeague),
    );
    const june21 = CivilDate(2027, 6, 21);
    final p = clock.prayerDay(june21);
    final mag = p.start[PrayerId.maghrib]!;
    expect(p.midnight, mag.add(p.nextFajr.difference(mag) ~/ 2));
    expect(p.midnight.day, 22);
    expectNear(p.midnight, '00:31');
    final at = tz.TZDateTime(london.zone, 2027, 6, 22, 0, 20);
    expect(clock.mizanDayOf(at), june21);
    expect(p.window(PrayerId.isha).contains(at), isTrue);
    expect(
      p.window(PrayerId.isha).contains(at.add(const Duration(minutes: 20))),
      isFalse,
    );
  });

  test('midnight across a DST night is halfway in real time', () {
    // London, 27-28 March 2027: clocks go forward at 01:00 GMT.
    final p = computePrayerDay(
      const CivilDate(2027, 3, 27),
      const GeoLocation(51.5074, -0.1278, 'Europe/London'),
      PrayerSettings.defaults(method: CalcMethod.muslimWorldLeague),
    );
    final mag = p.start[PrayerId.maghrib]!;
    expect(p.nextFajr.timeZoneOffset, const Duration(hours: 1));
    expect(p.midnight.difference(mag), p.nextFajr.difference(p.midnight));
    // Not 23:47, which halving the wall-clock hours would give.
    expectNear(p.midnight, '23:17', tol: 1);
  });

  test('Isha ends at midnight, halfway from sunset to Fajr (D1)', () {
    final mag = day.start[PrayerId.maghrib]!; // Umm al-Qura: at sunset
    final mid = mag.add(day.nextFajr.difference(mag) ~/ 2);
    expect(day.midnight, mid);
    expectNear(mid, '23:06');
    expect(
      day.window(PrayerId.isha),
      TimeWindow(day.start[PrayerId.isha]!, mid),
    );
    // Still owed until Fajr: the whole time runs on.
    expect(
      day.fullWindow(PrayerId.isha),
      TimeWindow(day.start[PrayerId.isha]!, day.nextFajr),
    );
    // From sunset, not from a Maghrib shifted by the method (Dubai: +3).
    final dubai = computePrayerDay(
      d,
      const GeoLocation(25.2048, 55.2708, 'Asia/Dubai'),
      PrayerSettings.defaults(method: CalcMethod.dubai),
    );
    final sunset = dubai.start[PrayerId.maghrib]!.subtract(
      const Duration(minutes: 3),
    );
    expect(dubai.midnight, sunset.add(dubai.nextFajr.difference(sunset) ~/ 2));
  });

  test('disliked times', () {
    final dt = day.dislikedTimes;
    expect(dt, hasLength(3));
    // The sun is a spear's length up about half an hour after sunrise, the
    // later of the two scholars' estimates (R5).
    expect(
      dt[0],
      TimeWindow(
        day.start[PrayerId.fajr]!,
        day.sunrise.add(const Duration(minutes: 30)),
      ),
    );
    final dhuhr = day.start[PrayerId.dhuhr]!;
    expect(
      dt[1],
      TimeWindow(dhuhr.subtract(const Duration(minutes: 10)), dhuhr),
    );
    expect(
      dt[2],
      TimeWindow(day.start[PrayerId.asr]!, day.start[PrayerId.maghrib]!),
    );
  });

  test('disliked times never overlap or pass Dhuhr (Bodø, 21 December)', () {
    final bodo = computePrayerDay(
      const CivilDate(2026, 12, 21),
      const GeoLocation(67.28, 14.40, 'Europe/Oslo'),
      PrayerSettings.defaults(
        method: CalcMethod.muslimWorldLeague,
      ).copyWith(highLat: HighLatRule.seventhOfTheNight),
    );
    final dhuhr = bodo.start[PrayerId.dhuhr]!;
    // The sun is up less than half an hour before Dhuhr.
    expect(bodo.sunrise.add(const Duration(minutes: 30)).isAfter(dhuhr), true);
    final dt = bodo.dislikedTimes;
    for (var i = 1; i < dt.length; i++) {
      expect(dt[i].start.isBefore(dt[i - 1].end), isFalse, reason: '$dt');
    }
    // From Dhuhr to Asr voluntary prayer is allowed.
    expect(dt.any((w) => w.contains(dhuhr)), isFalse, reason: '$dt');
    expect(dt.first.start, bodo.start[PrayerId.fajr]);
    expect(
      dt.last,
      TimeWindow(bodo.start[PrayerId.asr]!, bodo.start[PrayerId.maghrib]!),
    );
  });

  test('adjustment shifts a prayer', () {
    final adj = computePrayerDay(
      d,
      riyadh,
      base.copyWith(adjustments: {PrayerId.dhuhr: 5}),
    );
    expect(
      adj.start[PrayerId.dhuhr]!
          .difference(day.start[PrayerId.dhuhr]!)
          .inMinutes,
      5,
    );
  });

  test('Oslo midsummer is ordered', () {
    final oslo = computePrayerDay(
      const CivilDate(2027, 6, 21),
      const GeoLocation(59.9139, 10.7522, 'Europe/Oslo'),
      PrayerSettings.defaults(method: CalcMethod.muslimWorldLeague),
    );
    final seq = [
      oslo.start[PrayerId.fajr]!,
      oslo.sunrise,
      oslo.start[PrayerId.dhuhr]!,
      oslo.start[PrayerId.asr]!,
      oslo.start[PrayerId.maghrib]!,
      oslo.start[PrayerId.isha]!,
      oslo.nextFajr,
    ];
    for (var i = 1; i < seq.length; i++) {
      expect(seq[i - 1].isBefore(seq[i]), isTrue, reason: '$seq');
    }
  });

  test('inside the polar circle times resolve and stay ordered (R78)', () {
    for (final loc in const [
      GeoLocation(69.6492, 18.9553, 'Europe/Oslo'), // Tromso
      GeoLocation(68.97, 33.07, 'Europe/Moscow'), // Murmansk
    ]) {
      for (final date in const [
        CivilDate(2027, 6, 21),
        CivilDate(2026, 12, 21),
      ]) {
        final p = computePrayerDay(
          date,
          loc,
          PrayerSettings.defaults(method: CalcMethod.muslimWorldLeague),
        );
        final seq = [
          p.start[PrayerId.fajr]!,
          p.sunrise,
          p.start[PrayerId.dhuhr]!,
          p.start[PrayerId.asr]!,
          p.start[PrayerId.maghrib]!,
          p.start[PrayerId.isha]!,
          p.nextFajr,
        ];
        for (var i = 1; i < seq.length; i++) {
          expect(seq[i - 1].isBefore(seq[i]), isTrue, reason: '$loc $seq');
        }
      }
    }
  });

  void expectOrdered(CivilDate day, GeoLocation loc, PrayerSettings ps) {
    final p = computePrayerDay(day, loc, ps);
    final seq = [
      p.start[PrayerId.fajr]!,
      p.sunrise,
      p.start[PrayerId.dhuhr]!,
      p.start[PrayerId.asr]!,
      p.start[PrayerId.maghrib]!,
      p.start[PrayerId.isha]!,
      p.nextFajr,
    ];
    for (var i = 1; i < seq.length; i++) {
      expect(seq[i - 1].isBefore(seq[i]), isTrue, reason: '$day $loc $seq');
    }
    // Chosen times are never empty and never outlast the whole time.
    expect(p.midnight.isAfter(p.start[PrayerId.isha]!), isTrue);
    expect(p.midnight.isAfter(p.nextFajr), isFalse);
    final asrEnd = p.asrChosenEnd;
    if (asrEnd != null) {
      expect(asrEnd.isAfter(p.start[PrayerId.asr]!), isTrue);
      expect(asrEnd.isBefore(p.start[PrayerId.maghrib]!), isTrue);
    }
  }

  void sweep(GeoLocation loc, CivilDate from, CivilDate to, HighLatRule rule) {
    final ps = PrayerSettings.defaults(
      method: CalcMethod.muslimWorldLeague,
    ).copyWith(highLat: rule);
    for (var d = from; d.compareTo(to) <= 0; d = d.addDays(1)) {
      expectOrdered(d, loc, ps);
    }
  }

  group('far-north cities never throw', () {
    const from = CivilDate(2026, 11, 1), to = CivilDate(2027, 1, 31);
    test('Tromso', () {
      sweep(
        const GeoLocation(69.6492, 18.9553, 'Europe/Oslo'),
        from,
        to,
        HighLatRule.recommended,
      );
    });
    test('Murmansk', () {
      sweep(
        const GeoLocation(68.9585, 33.0827, 'Europe/Moscow'),
        from,
        to,
        HighLatRule.recommended,
      );
    });
    test('Longyearbyen', () {
      sweep(
        const GeoLocation(78.2232, 15.6267, 'Arctic/Longyearbyen'),
        from,
        to,
        HighLatRule.recommended,
      );
    });
    test('Reykjavik, middle of the night, summer', () {
      sweep(
        const GeoLocation(64.1466, -21.9426, 'Atlantic/Reykjavik'),
        const CivilDate(2027, 5, 1),
        const CivilDate(2027, 8, 31),
        HighLatRule.middleOfTheNight,
      );
    });
  });

  test('suggestedMethod', () {
    expect(suggestedMethod('SA'), CalcMethod.ummAlQura);
    expect(suggestedMethod('XX'), CalcMethod.muslimWorldLeague);
  });
}
