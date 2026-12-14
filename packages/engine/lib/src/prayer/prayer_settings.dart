import 'package:collection/collection.dart';

import '../config.dart';
import '../model/anchor.dart';

enum CalcMethod {
  ummAlQura,
  muslimWorldLeague,
  egyptian,
  karachi,
  northAmerica,
  moonsightingCommittee,
  dubai,
  gulfRegion,
  kuwait,
  qatar,
  singapore,
  indonesian,
  turkiye,
  tehran,
  jafari,
  jordan,
  morocco,
  algerian,
  tunisia,
  france,
  russia,
  portugal,
}

enum AsrMadhab { shafii, hanafi }

/// How long a Travelling "Staying" period may last and still shorten (D3).
/// [ibnBaz4Days]: planned for more than 4 days is resident (the cautious
/// view, and the default). [noLimit]: Ibn Uthaymeen's view.
enum TravelStayRule { ibnBaz4Days, noLimit }

enum HighLatRule {
  recommended,
  middleOfTheNight,
  seventhOfTheNight,
  twilightAngle,
}

CalcMethod suggestedMethod(String iso2) => switch (iso2.toUpperCase()) {
  'SA' => CalcMethod.ummAlQura,
  'AE' => CalcMethod.dubai,
  'KW' => CalcMethod.kuwait,
  'QA' => CalcMethod.qatar,
  'BH' || 'OM' => CalcMethod.gulfRegion,
  'EG' => CalcMethod.egyptian,
  'PK' || 'IN' || 'BD' || 'AF' => CalcMethod.karachi,
  'US' || 'CA' => CalcMethod.northAmerica,
  'GB' || 'IE' => CalcMethod.moonsightingCommittee,
  'TR' => CalcMethod.turkiye,
  'IR' => CalcMethod.tehran,
  'SG' || 'MY' => CalcMethod.singapore,
  'ID' => CalcMethod.indonesian,
  'JO' => CalcMethod.jordan,
  'MA' => CalcMethod.morocco,
  'DZ' => CalcMethod.algerian,
  'TN' => CalcMethod.tunisia,
  'FR' => CalcMethod.france,
  'RU' => CalcMethod.russia,
  'PT' => CalcMethod.portugal,
  _ => CalcMethod.muslimWorldLeague,
};

Map<String, int> _mapToJson(Map<PrayerId, int> m) => {
  for (final e in m.entries) e.key.name: e.value,
};
Map<PrayerId, int> _mapFromJson(Object? j) => {
  for (final e in (j as Map).entries)
    PrayerId.values.byName(e.key as String): e.value as int,
};

final class PrayerSettings {
  final CalcMethod method;
  final AsrMadhab asr;
  final HighLatRule highLat;
  final Map<PrayerId, int> adjustments;
  final int hijriOffsetDays;
  final Map<PrayerId, int> breakMinutes;
  final bool travelCombining;
  final bool jumuahAsDhuhr;
  final bool logPrayers;
  final bool quranInExcused;
  final int weekStart;
  final TravelStayRule travelStayRule;

  const PrayerSettings({
    required this.method,
    required this.asr,
    required this.highLat,
    required this.adjustments,
    required this.hijriOffsetDays,
    required this.breakMinutes,
    required this.travelCombining,
    required this.jumuahAsDhuhr,
    required this.logPrayers,
    required this.quranInExcused,
    required this.weekStart,
    this.travelStayRule = TravelStayRule.ibnBaz4Days,
  });

  factory PrayerSettings.defaults({required CalcMethod method}) =>
      PrayerSettings(
        method: method,
        asr: AsrMadhab.shafii,
        highLat: HighLatRule.recommended,
        adjustments: const {},
        hijriOffsetDays: 0,
        breakMinutes: {
          for (final p in PrayerId.values) p: kPrayerBreak.inMinutes,
        },
        travelCombining: true,
        jumuahAsDhuhr: false,
        logPrayers: true,
        quranInExcused: false,
        weekStart: DateTime.monday,
      );

  /// Changing Asr from Shafii to Hanafi turns [travelCombining] off unless
  /// passed explicitly (R91).
  PrayerSettings copyWith({
    CalcMethod? method,
    AsrMadhab? asr,
    HighLatRule? highLat,
    Map<PrayerId, int>? adjustments,
    int? hijriOffsetDays,
    Map<PrayerId, int>? breakMinutes,
    bool? travelCombining,
    bool? jumuahAsDhuhr,
    bool? logPrayers,
    bool? quranInExcused,
    int? weekStart,
    TravelStayRule? travelStayRule,
  }) => PrayerSettings(
    method: method ?? this.method,
    asr: asr ?? this.asr,
    highLat: highLat ?? this.highLat,
    adjustments: adjustments ?? this.adjustments,
    hijriOffsetDays: hijriOffsetDays ?? this.hijriOffsetDays,
    breakMinutes: breakMinutes ?? this.breakMinutes,
    travelCombining:
        travelCombining ??
        (asr == AsrMadhab.hanafi && this.asr == AsrMadhab.shafii
            ? false
            : this.travelCombining),
    jumuahAsDhuhr: jumuahAsDhuhr ?? this.jumuahAsDhuhr,
    logPrayers: logPrayers ?? this.logPrayers,
    quranInExcused: quranInExcused ?? this.quranInExcused,
    weekStart: weekStart ?? this.weekStart,
    travelStayRule: travelStayRule ?? this.travelStayRule,
  );

  Map<String, Object?> toJson() => {
    'method': method.name,
    'asr': asr.name,
    'highLat': highLat.name,
    'adjustments': _mapToJson(adjustments),
    'hijriOffsetDays': hijriOffsetDays,
    'breakMinutes': _mapToJson(breakMinutes),
    'travelCombining': travelCombining,
    'jumuahAsDhuhr': jumuahAsDhuhr,
    'logPrayers': logPrayers,
    'quranInExcused': quranInExcused,
    'weekStart': weekStart,
    'travelStayRule': travelStayRule.name,
  };

  factory PrayerSettings.fromJson(Map<String, Object?> j) => PrayerSettings(
    method: CalcMethod.values.byName(j['method'] as String),
    asr: AsrMadhab.values.byName(j['asr'] as String),
    highLat: HighLatRule.values.byName(j['highLat'] as String),
    adjustments: _mapFromJson(j['adjustments']),
    hijriOffsetDays: j['hijriOffsetDays'] as int,
    breakMinutes: _mapFromJson(j['breakMinutes']),
    travelCombining: j['travelCombining'] as bool,
    jumuahAsDhuhr: j['jumuahAsDhuhr'] as bool,
    logPrayers: j['logPrayers'] as bool,
    quranInExcused: j['quranInExcused'] as bool,
    weekStart: j['weekStart'] as int,
    // Absent in settings saved before D3.
    travelStayRule:
        TravelStayRule.values.asNameMap()[j['travelStayRule']] ??
        TravelStayRule.ibnBaz4Days,
  );

  static const _eq = MapEquality<PrayerId, int>();

  @override
  bool operator ==(Object other) =>
      other is PrayerSettings &&
      other.method == method &&
      other.asr == asr &&
      other.highLat == highLat &&
      _eq.equals(other.adjustments, adjustments) &&
      other.hijriOffsetDays == hijriOffsetDays &&
      _eq.equals(other.breakMinutes, breakMinutes) &&
      other.travelCombining == travelCombining &&
      other.jumuahAsDhuhr == jumuahAsDhuhr &&
      other.logPrayers == logPrayers &&
      other.quranInExcused == quranInExcused &&
      other.weekStart == weekStart &&
      other.travelStayRule == travelStayRule;

  @override
  int get hashCode => Object.hash(
    method,
    asr,
    highLat,
    _eq.hash(adjustments),
    hijriOffsetDays,
    _eq.hash(breakMinutes),
    travelCombining,
    jumuahAsDhuhr,
    logPrayers,
    quranInExcused,
    weekStart,
    travelStayRule,
  );
}
