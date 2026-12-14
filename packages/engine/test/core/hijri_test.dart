import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

void main() {
  // Reference: Aladhan gToH (calendarMethod=UAQ)
  test('hijriOf Umm al-Qura', () {
    expect(hijriOf(const CivilDate(2026, 12, 14)), const HijriDate(1448, 7, 5));
    expect(hijriOf(const CivilDate(2027, 2, 8)), const HijriDate(1448, 9, 1));
    expect(hijriOf(const CivilDate(2027, 3, 9)), const HijriDate(1448, 10, 1));
    expect(
      hijriOf(const CivilDate(2027, 5, 19)),
      const HijriDate(1448, 12, 13),
    );
  });
  test(
    'offset shifts hijri',
    () => expect(
      hijriOf(const CivilDate(2027, 2, 7), offsetDays: 1),
      const HijriDate(1448, 9, 1),
    ),
  );
  test('civilOf inverts hijriOf', () {
    expect(civilOf(const HijriDate(1448, 9, 1)), const CivilDate(2027, 2, 8));
    expect(
      civilOf(const HijriDate(1448, 9, 1), offsetDays: 1),
      const CivilDate(2027, 2, 7),
    );
  });
  test('iso and ramadan', () {
    expect(HijriDate.parse('1448-09-01'), const HijriDate(1448, 9, 1));
    expect(const HijriDate(1448, 9, 1).toIso(), '1448-09-01');
    expect(const HijriDate(1448, 9, 1).isRamadan, isTrue);
    expect(const HijriDate(1448, 8, 1).isRamadan, isFalse);
  });
}
