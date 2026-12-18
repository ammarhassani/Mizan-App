import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../data/repos/settings_repository.dart';

class City {
  final String name;
  final String countryCode;
  final double lat;
  final double lng;
  final String tzName;

  /// GeoNames' Arabic name (isolanguage=ar), when it has one.
  final String? arabicName;
  const City(
    this.name,
    this.countryCode,
    this.lat,
    this.lng,
    this.tzName, [
    this.arabicName,
  ]);
}

/// What asking the phone for its location came to.
sealed class LocationResult {
  const LocationResult();
}

final class Located extends LocationResult {
  const Located(this.location);
  final GeoLocation location;
}

/// Refused this time; asking again may still show the prompt.
final class Denied extends LocationResult {
  const Denied();
}

/// Refused for good: only the phone's settings can allow it now.
final class DeniedForever extends LocationResult {
  const DeniedForever();
}

/// Allowed, but no fix: location off, a timeout or an error.
final class Unavailable extends LocationResult {
  const Unavailable();
}

enum GeoPermission { denied, deniedForever, granted }

class GeoPoint {
  final double lat, lng;
  const GeoPoint(this.lat, this.lng);
}

/// Wraps geolocator so tests need no platform channels.
abstract class GeoPositionSource {
  Future<GeoPermission> checkPermission();
  Future<GeoPermission> requestPermission();

  /// Low accuracy, 10 s timeout; throws on failure. A fresh fix: on Android
  /// it checks the location settings first, and may show Google Play
  /// services' "Location Accuracy" dialog. Only on the user's own ask.
  Future<GeoPoint> getCurrentPosition();

  /// The phone's last known place, or null: no settings check, never a
  /// dialog.
  Future<GeoPoint?> getLastKnownPosition();

  Future<bool> openAppSettings();
}

class GeolocatorSource implements GeoPositionSource {
  GeoPermission _map(LocationPermission p) => switch (p) {
    LocationPermission.always ||
    LocationPermission.whileInUse => GeoPermission.granted,
    LocationPermission.deniedForever => GeoPermission.deniedForever,
    _ => GeoPermission.denied,
  };

  @override
  Future<GeoPermission> checkPermission() async =>
      _map(await Geolocator.checkPermission());

  @override
  Future<GeoPermission> requestPermission() async =>
      _map(await Geolocator.requestPermission());

  @override
  Future<GeoPoint> getCurrentPosition() async {
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 10),
      ),
    );
    return GeoPoint(p.latitude, p.longitude);
  }

  @override
  Future<GeoPoint?> getLastKnownPosition() async {
    final p = await Geolocator.getLastKnownPosition();
    return p == null ? null : GeoPoint(p.latitude, p.longitude);
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}

/// Arabic as typed, folded for search: harakat and tatweel dropped, alef
/// and hamza forms to their bare letter, taa marbuta to haa, alef maqsura
/// to yaa. Latin passes through.
String foldArabic(String s) => s
    .replaceAll(RegExp('[\u064B-\u0652\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه');

class _Row {
  final City city;
  final int population;
  final String key; // lowercased name
  final String asciiKey; // lowercased ASCII name
  final String arKey; // folded Arabic name, or empty
  _Row(this.city, this.population, this.key, this.asciiKey, this.arKey);

  bool startsWith(String q) =>
      key.startsWith(q) || asciiKey.startsWith(q) || arKey.startsWith(q);
  bool contains(String q) =>
      key.contains(q) || asciiKey.contains(q) || arKey.contains(q);
}

class LocationService {
  final GeoPositionSource _source;
  final Future<String> Function() _zone;
  final AssetBundle _bundle;
  LocationService(this._source, this._zone, this._bundle);

  /// Production wiring.
  factory LocationService.device() => LocationService(
    GeolocatorSource(),
    () async => (await FlutterTimezone.getLocalTimezone()).identifier,
    rootBundle,
  );

  Future<String> deviceTimeZone() => _zone();

  CalcMethod suggestedMethodFor(String countryCode) =>
      suggestedMethod(countryCode);

  /// Asks for when-in-use permission (first need), then reads one position.
  Future<LocationResult> fromDevice() async {
    try {
      var p = await _source.checkPermission();
      if (p == GeoPermission.denied) p = await _source.requestPermission();
      return switch (p) {
        GeoPermission.denied => const Denied(),
        GeoPermission.deniedForever => const DeniedForever(),
        GeoPermission.granted => Located(await _read()),
      };
    } catch (_) {
      return const Unavailable();
    }
  }

  /// The phone's settings for this app: where a refusal for good is undone.
  Future<void> openSettings() => _source.openAppSettings();

  Future<GeoLocation> _read() async {
    final pos = await _source.getCurrentPosition();
    return GeoLocation(pos.lat, pos.lng, await _zone());
  }

  /// A location saved from the device follows it; a chosen city never moves.
  /// It never prompts: no permission request and no fresh fix (whose
  /// settings check can show a dialog), only the phone's last known place;
  /// with none, the saved place stays (R11).
  Future<void> refreshOnResume(SettingsRepository settings) =>
      _refreshing ??= _refresh(settings).whenComplete(() => _refreshing = null);

  Future<void>? _refreshing;

  Future<void> _refresh(SettingsRepository settings) async {
    try {
      final saved = await settings.location();
      if (saved == null || await settings.cityLabel() != null) return;
      if (await _source.checkPermission() != GeoPermission.granted) return;
      final pos = await _source.getLastKnownPosition();
      if (pos == null) return;
      final now = GeoLocation(pos.lat, pos.lng, await _zone());
      if (now.tzName == saved.tzName &&
          _km(saved.lat, saved.lng, now.lat, now.lng) <= 1) {
        return;
      }
      // The read can take a while: a city chosen meanwhile wins.
      if (await settings.location() != saved ||
          await settings.cityLabel() != null) {
        return;
      }
      await settings.saveLocation(now);
    } catch (_) {
      // Best effort: keep the saved location.
    }
  }

  List<_Row>? _rows;

  Future<List<_Row>> _load() async =>
      _rows ??= _parse(await _bundle.loadString('assets/cities/cities.csv'));

  static List<_Row> _parse(String csv) {
    final rows = <_Row>[];
    final lines = csv.split('\n');
    for (final line in lines.skip(1)) {
      final f = line.trim().split(',');
      if (f.length < 6) continue;
      final ar = f.length > 7 && f[7].isNotEmpty ? f[7] : null;
      final city = City(
        f[0],
        f[1],
        double.parse(f[2]),
        double.parse(f[3]),
        f[4],
        ar,
      );
      final ascii = f.length > 6 && f[6].isNotEmpty ? f[6] : f[0];
      rows.add(
        _Row(
          city,
          int.tryParse(f[5]) ?? 0,
          f[0].toLowerCase(),
          ascii.toLowerCase(),
          ar == null ? '' : foldArabic(ar),
        ),
      );
    }
    return rows;
  }

  /// Prefix matches first, then substring; each by population, then name.
  /// Latin matches the name or its ASCII form; Arabic, the folded Arabic
  /// name ([foldArabic]).
  Future<List<City>> search(String query, {int limit = 20}) async {
    final q = foldArabic(query.trim().toLowerCase());
    if (q.isEmpty) return [];
    final prefix = <_Row>[], contains = <_Row>[];
    for (final r in await _load()) {
      if (r.startsWith(q)) {
        prefix.add(r);
      } else if (r.contains(q)) {
        contains.add(r);
      }
    }
    int order(_Row a, _Row b) => b.population != a.population
        ? b.population.compareTo(a.population)
        : a.city.name.compareTo(b.city.name);
    return ([
      ...prefix..sort(order),
      ...contains..sort(order),
    ]).take(limit).map((r) => r.city).toList();
  }

  /// The city in the file closest to [at]: its country suggests the prayer
  /// time method for a location read from the phone.
  // ponytail: a linear scan of ~34k rows, once per GPS fix.
  Future<City?> nearest(GeoLocation at) async {
    City? best;
    var d = double.infinity;
    for (final r in await _load()) {
      final k = _km(at.lat, at.lng, r.city.lat, r.city.lng);
      if (k < d) (best, d) = (r.city, k);
    }
    return best;
  }

  static double _km(double lat1, double lng1, double lat2, double lng2) {
    double rad(double d) => d * math.pi / 180;
    final a =
        math.pow(math.sin(rad(lat2 - lat1) / 2), 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.pow(math.sin(rad(lng2 - lng1) / 2), 2);
    return 12742 * math.asin(math.sqrt(a));
  }
}
