import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/l10n_ext.dart' show amountText;
import 'package:mizan/l10n/digits.dart';

void main() {
  test('an amount: at most two decimals, no float noise, no trailing '
      'zeros (M8)', () {
    expect(amountText(.1 + .2), '0.3');
    expect(amountText(1.25), '1.25');
    expect(amountText(2.0), '2');
    expect(amountText(0.333333), '0.33');
    expect(amountText(1.999), '2');
    expect(amountText(3), '3');
  });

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
  test('a decimal point between digits becomes the Arabic decimal mark, '
      'and back; a sentence\'s full stop stays', () {
    expect(formatDigits('1.5', arabic: true), '١٫٥');
    expect(formatDigits('١٫٥', arabic: false), '1.5');
    expect(formatDigits('1.25 of 3 L', arabic: true), '١٫٢٥ of ٣ L');
    expect(formatDigits('Day 3.', arabic: true), 'Day ٣.');
    expect(formatDigits('Vit. D', arabic: true), 'Vit. D');
    expect(formatDigits('1.5', arabic: false), '1.5');
  });
}
