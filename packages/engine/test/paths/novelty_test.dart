import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

void main() {
  final d = CivilDate(2026, 1, 1);
  bool allows(int day, {int? last}) => noveltyAllows(
    firstDay: d,
    today: d.addDays(day),
    lastIntroduced: last == null ? null : d.addDays(last),
  );

  test('nothing new in the first week', () {
    expect(allows(6), isFalse);
    expect(allows(7), isTrue);
  });
  test('then one new thing per 7 days', () {
    expect(allows(10, last: 7), isFalse);
    expect(allows(14, last: 7), isTrue);
  });
  test('after day 90 the usual rules apply', () {
    expect(allows(95, last: 94), isTrue);
  });
}
