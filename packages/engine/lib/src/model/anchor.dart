enum PrayerId { fajr, dhuhr, asr, maghrib, isha }

/// A moment in the day that other times can be expressed relative to.
sealed class AnchorRef {
  const AnchorRef();

  Map<String, Object?> toJson();

  static AnchorRef fromJson(Map<String, Object?> j) => switch (j['type']) {
    'prayerStart' => PrayerStartAnchor(
      PrayerId.values.byName(j['prayer'] as String),
    ),
    'prayerEnd' => PrayerEndAnchor(
      PrayerId.values.byName(j['prayer'] as String),
    ),
    'sunrise' => const SunriseAnchor(),
    'axiomStart' => AxiomStartAnchor(j['axiomId'] as String),
    'axiomEnd' => AxiomEndAnchor(j['axiomId'] as String),
    'itemDone' => ItemDoneAnchor(j['itemId'] as String),
    final t => throw FormatException('Unknown anchor type', t),
  };
}

final class PrayerStartAnchor extends AnchorRef {
  final PrayerId prayer;
  const PrayerStartAnchor(this.prayer);
  @override
  Map<String, Object?> toJson() => {
    'type': 'prayerStart',
    'prayer': prayer.name,
  };
  @override
  bool operator ==(Object other) =>
      other is PrayerStartAnchor && other.prayer == prayer;
  @override
  int get hashCode => Object.hash('prayerStart', prayer);
}

final class PrayerEndAnchor extends AnchorRef {
  final PrayerId prayer;
  const PrayerEndAnchor(this.prayer);
  @override
  Map<String, Object?> toJson() => {'type': 'prayerEnd', 'prayer': prayer.name};
  @override
  bool operator ==(Object other) =>
      other is PrayerEndAnchor && other.prayer == prayer;
  @override
  int get hashCode => Object.hash('prayerEnd', prayer);
}

final class SunriseAnchor extends AnchorRef {
  const SunriseAnchor();
  @override
  Map<String, Object?> toJson() => {'type': 'sunrise'};
  @override
  bool operator ==(Object other) => other is SunriseAnchor;
  @override
  int get hashCode => 'sunrise'.hashCode;
}

final class AxiomStartAnchor extends AnchorRef {
  final String axiomId;
  const AxiomStartAnchor(this.axiomId);
  @override
  Map<String, Object?> toJson() => {'type': 'axiomStart', 'axiomId': axiomId};
  @override
  bool operator ==(Object other) =>
      other is AxiomStartAnchor && other.axiomId == axiomId;
  @override
  int get hashCode => Object.hash('axiomStart', axiomId);
}

final class AxiomEndAnchor extends AnchorRef {
  final String axiomId;
  const AxiomEndAnchor(this.axiomId);
  @override
  Map<String, Object?> toJson() => {'type': 'axiomEnd', 'axiomId': axiomId};
  @override
  bool operator ==(Object other) =>
      other is AxiomEndAnchor && other.axiomId == axiomId;
  @override
  int get hashCode => Object.hash('axiomEnd', axiomId);
}

/// The moment another item was completed. Only valid as `AfterEventTiming.anchor`.
final class ItemDoneAnchor extends AnchorRef {
  final String itemId;
  const ItemDoneAnchor(this.itemId);
  @override
  Map<String, Object?> toJson() => {'type': 'itemDone', 'itemId': itemId};
  @override
  bool operator ==(Object other) =>
      other is ItemDoneAnchor && other.itemId == itemId;
  @override
  int get hashCode => Object.hash('itemDone', itemId);
}
