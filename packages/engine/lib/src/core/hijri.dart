import 'package:hijri/hijri_calendar.dart';

import 'civil_date.dart';

final class HijriDate {
  final int year, month, day;
  const HijriDate(this.year, this.month, this.day);

  static HijriDate parse(String iso) {
    final p = iso.split('-').map(int.parse).toList();
    if (p.length != 3) throw FormatException('Bad date', iso);
    return HijriDate(p[0], p[1], p[2]);
  }

  bool get isRamadan => month == 9;

  String toIso() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;
  @override
  int get hashCode => Object.hash(year, month, day);
  @override
  String toString() => 'H${toIso()}';
}

HijriDate hijriOf(CivilDate d, {int offsetDays = 0}) {
  final s = d.addDays(offsetDays);
  final h = HijriCalendar.fromDate(DateTime(s.year, s.month, s.day));
  return HijriDate(h.hYear, h.hMonth, h.hDay);
}

CivilDate civilOf(HijriDate h, {int offsetDays = 0}) => CivilDate.of(
  HijriCalendar().hijriToGregorian(h.year, h.month, h.day),
).addDays(-offsetDays);
