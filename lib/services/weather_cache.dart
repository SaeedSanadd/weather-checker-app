import 'dart:convert';

import '../models/place.dart';
import '../models/weather_report.dart';
import 'storage.dart';

/// Keeps the last report for each location, so the app opens instantly and
/// still has something to show without a connection.
class WeatherCache {
  WeatherCache(this._store);

  /// Bump when the stored format changes; older entries are then ignored.
  static const formatVersion = 1;

  final KeyValueStore _store;

  /// Storage key for [place], or for the device's own location when null.
  static String keyFor(Place? place) =>
      place == null ? 'weather.current' : 'weather.place.${place.id}';

  Future<WeatherReport?> load(Place? place) async {
    try {
      final raw = await _store.read(keyFor(place));
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (json['version'] != formatVersion) return null;
      return WeatherReport.fromJson(json['report'] as Map<String, dynamic>);
    } catch (_) {
      return null; // Unreadable cache is the same as no cache.
    }
  }

  Future<void> save(Place? place, WeatherReport report) async {
    try {
      await _store.write(
        keyFor(place),
        jsonEncode({'version': formatVersion, 'report': report.toJson()}),
      );
    } catch (_) {
      // Caching is best-effort.
    }
  }

  Future<void> remove(Place place) async {
    try {
      await _store.delete(keyFor(place));
    } catch (_) {}
  }
}
