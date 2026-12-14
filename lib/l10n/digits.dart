// Callers apply formatDigits to every interpolated number, per the user's digit setting.
const _arabicZero = 0x0660;

/// Maps 0-9 <-> ٠-٩ (Arabic-Indic). Other characters are unchanged.
String formatDigits(String s, {required bool arabic}) {
  final out = StringBuffer();
  for (final c in s.runes) {
    if (arabic && c >= 0x30 && c <= 0x39) {
      out.writeCharCode(c - 0x30 + _arabicZero);
    } else if (!arabic && c >= _arabicZero && c <= _arabicZero + 9) {
      out.writeCharCode(c - _arabicZero + 0x30);
    } else {
      out.writeCharCode(c);
    }
  }
  return out.toString();
}
