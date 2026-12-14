import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

void main() {
  test('pages a day: what is left over the days left, rounded up', () {
    final a = khatmaPlan(pagesRead: 0, daysLeft: 30, floor: 20);
    expect((a.pagesPerDay, a.stretch), (21, false));
    final b = khatmaPlan(pagesRead: 0, daysLeft: 30, floor: 2);
    expect((b.pagesPerDay, b.stretch), (21, true));
    expect(khatmaPlan(pagesRead: 600, daysLeft: 2, floor: 1).pagesPerDay, 2);
  });

  test('stretch only above four times the floor', () {
    expect(khatmaPlan(pagesRead: 0, daysLeft: 30, floor: 5.25).stretch, false);
    expect(khatmaPlan(pagesRead: 0, daysLeft: 30, floor: 5).stretch, true);
  });

  test('never past 201 pages a day: no khatma under three days', () {
    for (final days in [1, 2, 3]) {
      expect(
        khatmaPlan(pagesRead: 0, daysLeft: days, floor: 1).pagesPerDay,
        201,
        reason: '$days',
      );
    }
    for (var read = 0; read <= 604; read += 4) {
      for (var days = 1; days <= 30; days++) {
        expect(
          khatmaPlan(pagesRead: read, daysLeft: days, floor: 1).pagesPerDay,
          lessThanOrEqualTo(201),
        );
      }
    }
  });

  test('a finished khatma asks for nothing', () {
    final p = khatmaPlan(pagesRead: 604, daysLeft: 5, floor: 2);
    expect((p.pagesPerDay, p.stretch), (0, false));
  });

  test('no days left is a caller error', () {
    expect(
      () => khatmaPlan(pagesRead: 0, daysLeft: 0, floor: 2),
      throwsArgumentError,
    );
  });

  test('a floor of zero or less is a caller error', () {
    for (final floor in [0.0, -1.0]) {
      expect(
        () => khatmaPlan(pagesRead: 0, daysLeft: 30, floor: floor),
        throwsArgumentError,
        reason: '$floor',
      );
    }
  });

  test('the last day of Ramadan passes 1: the rest, capped', () {
    expect(khatmaPlan(pagesRead: 500, daysLeft: 1, floor: 2).pagesPerDay, 104);
    expect(khatmaPlan(pagesRead: 0, daysLeft: 1, floor: 2).pagesPerDay, 201);
  });
}
