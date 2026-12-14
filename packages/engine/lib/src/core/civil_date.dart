/// A calendar date without time or zone.
final class CivilDate implements Comparable<CivilDate> {
  final int year, month, day;
  const CivilDate(this.year, this.month, this.day);

  static CivilDate of(DateTime local) =>
      CivilDate(local.year, local.month, local.day);

  static CivilDate parse(String iso) {
    final p = iso.split('-').map(int.parse).toList();
    if (p.length != 3) throw FormatException('Bad date', iso);
    return CivilDate(p[0], p[1], p[2]);
  }

  // UTC avoids DST skew in day arithmetic.
  DateTime get _utc => DateTime.utc(year, month, day);

  CivilDate addDays(int n) => of(_utc.add(Duration(days: n)));
  int daysUntil(CivilDate other) => other._utc.difference(_utc).inDays;
  int get weekday => _utc.weekday;

  String toIso() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(CivilDate o) => year != o.year
      ? year - o.year
      : month != o.month
      ? month - o.month
      : day - o.day;

  @override
  bool operator ==(Object other) =>
      other is CivilDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;
  @override
  int get hashCode => Object.hash(year, month, day);
  @override
  String toString() => toIso();
}

/// The first day of [d]'s week, for weeks starting on [weekStart]
/// (`DateTime.monday`..`DateTime.sunday`).
CivilDate weekStartOf(CivilDate d, int weekStart) =>
    d.addDays(-((d.weekday - weekStart) % 7));
