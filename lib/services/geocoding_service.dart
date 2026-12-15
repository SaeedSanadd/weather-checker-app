import 'package:http/http.dart' as http;

import '../models/place.dart';
import 'json_http.dart';

/// City search using Open-Meteo's free geocoding API (no key needed).
class GeocodingService {
  GeocodingService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final Duration timeout;
  final http.Client _client;

  /// Searches places by name. Names come back in [languageCode] where known.
  /// Queries shorter than 2 characters return nothing without a request.
  Future<List<Place>> search(
    String query, {
    String languageCode = 'en',
    int count = 10,
  }) async {
    final name = query.trim();
    if (name.length < 2) return const [];

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name,
      'count': '$count',
      'language': languageCode,
      'format': 'json',
    });
    final json = await getJson(_client, uri, timeout: timeout);
    // No "results" key at all means no matches.
    return parseResponse(() => [
          for (final result in json['results'] as List<dynamic>? ?? const [])
            Place.fromOpenMeteoGeocoding(result as Map<String, dynamic>),
        ]);
  }

  void close() => _client.close();
}
