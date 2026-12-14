import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/scrubber.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    initEngineTimeZones();
    fixtureSeasons = SeasonPack.fromJsonList([
      for (final f in Directory('assets/content/seasons').listSync())
        if (f.path.endsWith('.json'))
          for (final j in jsonDecode((f as File).readAsStringSync()) as List)
            (j as Map).cast<String, Object?>(),
    ]);
  });

  tz.TZDateTime at(int day, int h, int m) =>
      tz.TZDateTime(tz.getLocation('Asia/Riyadh'), 2026, 12, day, h, m);

  test('every fixture item validates', () {
    expect(fixtureItems, isNotEmpty);
    for (final i in fixtureItems) {
      expect(i.validate(), isEmpty, reason: i.id);
    }
  });

  test('12:00 shows the Dhuhr card first', () {
    final ctx = fixtureContext(at(14, 12, 0), const []);
    final q = buildNowQueue(at(14, 12, 0), ctx);
    expect(q.cards.first.ref, ItemRef.prayer(PrayerId.dhuhr));
  });

  test('00:30 next day is still Mizan day 14, Isha shown', () {
    final s = ScrubberState()..setTime(at(15, 0, 30));
    expect(s.context.mizanDay, const CivilDate(2026, 12, 14));
    expect(s.queue.cards.first.ref, ItemRef.prayer(PrayerId.isha));
  });
}
