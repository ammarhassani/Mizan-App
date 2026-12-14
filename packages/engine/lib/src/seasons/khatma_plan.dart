/// Mushaf pages (Madinah print).
const _quranPages = 604;

/// The `quran_wird` ceiling: no khatma under three days (Abu Dawud 1394).
const _maxPagesPerDay = 201;

/// The Ramadan khatma card's plan (spec §6.11).
final class KhatmaPlan {
  final double pagesPerDay;

  /// The plan is over four times the user's floor, so the card also offers
  /// keeping the floor instead, with no pressure.
  final bool stretch;
  const KhatmaPlan({required this.pagesPerDay, required this.stretch});
}

/// Pages a day to finish the rest of the Quran in [daysLeft] days, rounded
/// up and capped at 201; [floor] is the user's own pages-a-day floor.
KhatmaPlan khatmaPlan({
  required int pagesRead,
  required int daysLeft,
  required double floor,
}) {
  if (daysLeft < 1) throw ArgumentError.value(daysLeft, 'daysLeft');
  final left = (_quranPages - pagesRead).clamp(0, _quranPages);
  final perDay = (left / daysLeft).ceil().clamp(0, _maxPagesPerDay).toDouble();
  return KhatmaPlan(pagesPerDay: perDay, stretch: perDay > 4 * floor);
}
