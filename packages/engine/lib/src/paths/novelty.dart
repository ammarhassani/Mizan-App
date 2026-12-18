import '../core/civil_date.dart';

/// The habit-forming window (spec §6.16): new offers wait out week 1, then
/// come at most one per 7 days until day 90.
const kNoveltyDays = 90, kNoveltyQuietDays = 7, kNoveltySpacingDays = 7;

/// Whether a new step-up offer or fresh-start card may show [today].
/// Dated worship seasons and the next rung after a completion are not
/// gated by this.
bool noveltyAllows({
  required CivilDate firstDay,
  required CivilDate today,
  CivilDate? lastIntroduced,
}) {
  final age = firstDay.daysUntil(today);
  if (age >= kNoveltyDays) return true;
  if (age < kNoveltyQuietDays) return false;
  return lastIntroduced == null ||
      lastIntroduced.daysUntil(today) >= kNoveltySpacingDays;
}
