import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(initEngineTimeZones);
  test('TimeWindow is half-open', () {
    final loc = tz.getLocation('Asia/Riyadh');
    final s = tz.TZDateTime(loc, 2026, 12, 14, 12);
    final e = tz.TZDateTime(loc, 2026, 12, 14, 15);
    final w = TimeWindow(s, e);
    expect(w.contains(s), isTrue);
    expect(w.contains(e.subtract(const Duration(microseconds: 1))), isTrue);
    expect(w.contains(e), isFalse);
    expect(w.contains(s.subtract(const Duration(microseconds: 1))), isFalse);
    expect(w.length, const Duration(hours: 3));
  });
  test('GeoLocation json and zone', () {
    const g = GeoLocation(24.7, 46.7, 'Asia/Riyadh');
    expect(GeoLocation.fromJson(g.toJson()), g);
    expect(g.zone.name, 'Asia/Riyadh');
    initEngineTimeZones();
  });
}
