import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/l10n/digits.dart';

void main() {
  test('western to arabic-indic', () {
    expect(formatDigits('12:05', arabic: true), '١٢:٠٥');
  });
  test('arabic-indic to western', () {
    expect(formatDigits('١٢:٠٥', arabic: false), '12:05');
  });
  test('mixed text keeps other characters', () {
    expect(formatDigits('Day 40 - اليوم ٣', arabic: true), 'Day ٤٠ - اليوم ٣');
    expect(formatDigits('Day 40 - اليوم ٣', arabic: false), 'Day 40 - اليوم 3');
  });
}
