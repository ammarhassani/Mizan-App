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
  const City(this.name, this.countryCode, this.lat, this.lng, this.tzName);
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

  /// Low accuracy, 10 s timeout; throws on failure.
  Future<GeoPoint> getCurrentPosition();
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
}

class _Row {
  final City city;
  final int population;
  final String key; // lowercased name
  final String asciiKey; // lowercased ASCII name
  _Row(this.city, this.population, this.key, this.asciiKey);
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
  /// Null on denial, timeout or any error.
  Future<GeoLocation?> fromDevice() async {
    try {
      var p = await _source.checkPermission();
      if (p == GeoPermission.denied) p = await _source.requestPermission();
      if (p != GeoPermission.granted) return null;
      return await _read();
    } catch (_) {
      return null;
    }
  }

  Future<GeoLocation> _read() async {
    final pos = await _source.getCurrentPosition();
    return GeoLocation(pos.lat, pos.lng, await _zone());
  }

  /// A location saved from the device follows it; a chosen city never moves.
  /// Never requests permission.
  Future<void> refreshOnResume(SettingsRepository settings) =>
      _refreshing ??= _refresh(settings).whenComplete(() => _refreshing = null);

  Future<void>? _refreshing;

  Future<void> _refresh(SettingsRepository settings) async {
    try {
      final saved = await settings.location();
      if (saved == null || await settings.cityLabel() != null) return;
      if (await _source.checkPermission() != GeoPermission.granted) return;
      final now = await _read();
      if (now.tzName == saved.tzName &&
          _km(saved.lat, saved.lng, now.lat, now.lng) <= 1) {
        return;
      }
      // The GPS read takes seconds: a city chosen meanwhile wins.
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
      final city = City(
        f[0],
        f[1],
        double.parse(f[2]),
        double.parse(f[3]),
        f[4],
      );
      final ascii = f.length > 6 && f[6].isNotEmpty ? f[6] : f[0];
      rows.add(
        _Row(
          city,
          int.tryParse(f[5]) ?? 0,
          f[0].toLowerCase(),
          ascii.toLowerCase(),
        ),
      );
    }
    return rows;
  }

  /// Prefix matches first, then substring; each by population, then name.
  Future<List<City>> search(String query, {int limit = 20}) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    final prefix = <_Row>[], contains = <_Row>[];
    for (final r in await _load()) {
      if (r.key.startsWith(q) || r.asciiKey.startsWith(q)) {
        prefix.add(r);
      } else if (r.key.contains(q) || r.asciiKey.contains(q)) {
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
