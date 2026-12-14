import '../calendar/day_clock.dart';
import '../core/civil_date.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../prayer/prayer_settings.dart';
import '../seasons/season_def.dart';

/// Everything the engine needs to judge one Mizan day.
final class DayContext {
  final DayClock clock;
  final CivilDate mizanDay;
  final Map<String, ItemHistory> items;
  final EffectiveEvents events;
  final SeasonPack seasons;
  final PrayerSettings settings;

  const DayContext({
    required this.clock,
    required this.mizanDay,
    required this.items,
    required this.events,
    required this.seasons,
    required this.settings,
  });
}
