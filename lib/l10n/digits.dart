// Callers apply formatDigits to every interpolated number, per the user's digit setting.
const _arabicZero = 0x0660;
const _arabicDecimal = 0x066B; // ٫

bool _digit(int c) =>
    (c >= 0x30 && c <= 0x39) || (c >= _arabicZero && c <= _arabicZero + 9);

/// Maps 0-9 <-> ٠-٩ (Arabic-Indic), and a decimal point between two digits
/// <-> ٫. Other characters are unchanged, a sentence's full stop included.
String formatDigits(String s, {required bool arabic}) {
  final cs = s.runes.toList();
  final out = StringBuffer();
  for (var i = 0; i < cs.length; i++) {
    final c = cs[i];
    final decimal =
        i > 0 && i < cs.length - 1 && _digit(cs[i - 1]) && _digit(cs[i + 1]);
    if (arabic && c >= 0x30 && c <= 0x39) {
      out.writeCharCode(c - 0x30 + _arabicZero);
    } else if (!arabic && c >= _arabicZero && c <= _arabicZero + 9) {
      out.writeCharCode(c - _arabicZero + 0x30);
    } else if (decimal && arabic && c == 0x2E) {
      out.writeCharCode(_arabicDecimal);
    } else if (decimal && !arabic && c == _arabicDecimal) {
      out.write('.');
    } else {
      out.writeCharCode(c);
    }
  }
  return out.toString();
}
