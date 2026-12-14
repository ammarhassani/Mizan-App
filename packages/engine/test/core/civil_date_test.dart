import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

void main() {
  test('addDays crosses month and leap year', () {
    expect(
      const CivilDate(2028, 2, 28).addDays(1),
      const CivilDate(2028, 2, 29),
    );
    expect(
      const CivilDate(2026, 12, 31).addDays(1),
      const CivilDate(2027, 1, 1),
    );
    expect(
      const CivilDate(2026, 3, 1).addDays(-1),
      const CivilDate(2026, 2, 28),
    );
  });
  test('weekStartOf: the latest weekStart day on or before d (R88)', () {
    const mon = CivilDate(2026, 12, 14);
    expect(weekStartOf(mon, DateTime.monday), mon);
    expect(weekStartOf(mon, DateTime.saturday), const CivilDate(2026, 12, 12));
    expect(weekStartOf(mon, DateTime.tuesday), const CivilDate(2026, 12, 8));
    expect(weekStartOf(const CivilDate(2026, 12, 20), DateTime.monday), mon);
  });
  test('daysUntil', () {
    expect(
      const CivilDate(2026, 12, 14).daysUntil(const CivilDate(2026, 12, 18)),
      4,
    );
    expect(
      const CivilDate(2026, 12, 18).daysUntil(const CivilDate(2026, 12, 14)),
      -4,
    );
  });
  test(
    'weekday',
    () => expect(const CivilDate(2026, 12, 18).weekday, DateTime.friday),
  );
  test('iso round trip', () {
    expect(CivilDate.parse('2026-12-14'), const CivilDate(2026, 12, 14));
    expect(const CivilDate(2026, 1, 5).toIso(), '2026-01-05');
  });
  test('of and compare', () {
    expect(
      CivilDate.of(DateTime(2026, 12, 14, 23, 59)),
      const CivilDate(2026, 12, 14),
    );
    expect(
      const CivilDate(2026, 12, 14).compareTo(const CivilDate(2027, 1, 1)),
      lessThan(0),
    );
    expect(
      const CivilDate(2026, 12, 14).hashCode,
      const CivilDate(2026, 12, 14).hashCode,
    );
  });
}
