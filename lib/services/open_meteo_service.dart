import 'package:http/http.dart' as http;

import '../models/current_weather.dart';
import '../models/daily_forecast.dart';
import '../models/hourly_forecast.dart';
import '../models/weather_report.dart';
import 'json_http.dart';
import 'weather_service.dart';

/// Open-Meteo (https://open-meteo.com): free, no API key or sign-up.
///
/// Open-Meteo has no place names, so for the device's own location the city
/// name comes from BigDataCloud's free client-side reverse geocoding, also
/// keyless. If that lookup fails the weather is still shown.
class OpenMeteoService implements WeatherService {
  OpenMeteoService({
    http.Client? client,
    DateTime Function()? clock,
    this.timeout = const Duration(seconds: 15),
    this.placeNameTimeout = const Duration(seconds: 5),
  })  : _client = client ?? http.Client(),
        _clock = clock ?? DateTime.now;

  final Duration timeout;
  final Duration placeNameTimeout;
  final http.Client _client;
  final DateTime Function() _clock;

  static const _currentFields = 'temperature_2m,relative_humidity_2m,'
      'apparent_temperature,is_day,weather_code,wind_speed_10m,'
      'wind_direction_10m';
  static const _hourlyFields =
      'temperature_2m,weather_code,precipitation_probability,is_day';
  static const _dailyFields = 'weather_code,temperature_2m_max,'
      'temperature_2m_min,precipitation_probability_max,wind_speed_10m_max,'
      'relative_humidity_2m_mean';

  @override
  String get attribution => 'Open-Meteo.com';

  @override
  Future<WeatherReport> fetchReport({
    required double latitude,
    required double longitude,
    int forecastDays = 3,
    String? placeName,
    String languageCode = 'en',
  }) async {
    final now = _clock();
    final forecastUri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toStringAsFixed(4),
      'longitude': longitude.toStringAsFixed(4),
      'current': _currentFields,
      'hourly': _hourlyFields,
      'daily': _dailyFields,
      'wind_speed_unit': 'ms',
      'timezone': 'auto',
      'forecast_days': '${forecastDays + 1}', // today + the days we show
    });

    final results = await Future.wait<Object>([
      getJson(_client, forecastUri, timeout: timeout),
      placeName != null
          ? Future.value(placeName)
          : _lookUpPlaceName(latitude, longitude, languageCode),
    ]);
    final json = results[0] as Map<String, dynamic>;
    final name = results[1] as String;

    return parseResponse(
      () => WeatherReport(
        current: CurrentWeather.fromOpenMeteo(json, locationName: name),
        forecast: DailyForecast.listFromOpenMeteo(json, days: forecastDays),
        hourly: HourlyForecast.listFromOpenMeteo(json),
        fetchedAt: now,
      ),
    );
  }

  void close() => _client.close();

  /// Best-effort "City, CC" for the coordinates; empty on any failure.
  Future<String> _lookUpPlaceName(
    double latitude,
    double longitude,
    String languageCode,
  ) async {
    try {
      final uri = Uri.https(
        'api.bigdatacloud.net',
        '/data/reverse-geocode-client',
        {
          'latitude': latitude.toStringAsFixed(4),
          'longitude': longitude.toStringAsFixed(4),
          'localityLanguage': languageCode,
        },
      );
      final json = await getJson(_client, uri, timeout: placeNameTimeout);
      return placeNameFromBigDataCloud(json);
    } catch (_) {
      return '';
    }
  }
}

/// "City, CC" from a BigDataCloud reverse-geocoding response.
String placeNameFromBigDataCloud(Map<String, dynamic> json) {
  String field(String key) => (json[key] as String? ?? '').trim();
  final place = [field('city'), field('locality'), field('principalSubdivision')]
      .firstWhere((s) => s.isNotEmpty, orElse: () => '');
  return [place, field('countryCode')].where((s) => s.isNotEmpty).join(', ');
}
