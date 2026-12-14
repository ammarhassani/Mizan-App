import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

bool _tzReady = false;

/// Loads the tz database once; safe to call repeatedly.
void initEngineTimeZones() {
  if (_tzReady) return;
  tzdata.initializeTimeZones();
  _tzReady = true;
}

final class GeoLocation {
  final double lat, lng;
  final String tzName;
  const GeoLocation(this.lat, this.lng, this.tzName);

  tz.Location get zone => tz.getLocation(tzName);

  Map<String, Object?> toJson() => {'lat': lat, 'lng': lng, 'tzName': tzName};
  factory GeoLocation.fromJson(Map<String, Object?> j) => GeoLocation(
    (j['lat'] as num).toDouble(),
    (j['lng'] as num).toDouble(),
    j['tzName'] as String,
  );

  @override
  bool operator ==(Object other) =>
      other is GeoLocation &&
      other.lat == lat &&
      other.lng == lng &&
      other.tzName == tzName;
  @override
  int get hashCode => Object.hash(lat, lng, tzName);
  @override
  String toString() => 'GeoLocation($lat, $lng, $tzName)';
}
