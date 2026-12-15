import 'package:http/http.dart' as http;

import '../models/current_weather.dart';
import '../models/daily_forecast.dart';
import '../models/hourly_forecast.dart';
import '../models/weather_report.dart';
import 'json_http.dart';
import 'weather_service.dart';

/// OpenWeather's free "Current weather" and "5 day / 3 hour forecast" APIs.
/// Needs an API key from https://home.openweathermap.org/api_keys
class OpenWeatherService implements WeatherService {
  OpenWeatherService({
    required this.apiKey,
    http.Client? client,
    DateTime Function()? clock,
    this.timeout = const Duration(seconds: 15),
  })  : _client = client ?? http.Client(),
        _clock = clock ?? DateTime.now;

  static const _host = 'api.openweathermap.org';

  static const missingApiKeyError = WeatherApiException(
    WeatherErrorKind.missingApiKey,
    'No OpenWeather API key was provided. Run the app with '
    '--dart-define-from-file=env.json (see README.md).',
  );

  final String apiKey;
  final Duration timeout;
  final http.Client _client;
  final DateTime Function() _clock;

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  @override
  String get attribution => 'OpenWeather';

  @override
  Future<WeatherReport> fetchReport({
    required double latitude,
    required double longitude,
    int forecastDays = 3,
    String? placeName,
    String languageCode = 'en',
  }) async {
    final now = _clock();
    final responses = await Future.wait([
      _get('/data/2.5/weather', latitude, longitude),
      _get('/data/2.5/forecast', latitude, longitude),
    ]);
    final (currentJson, forecastJson) = (responses[0], responses[1]);

    return parseResponse(() {
      final current = CurrentWeather.fromOpenWeather(currentJson);
      return WeatherReport(
        current: placeName == null ? current : current.copyWith(locationName: placeName),
        forecast: DailyForecast.listFromOpenWeather(
          forecastJson,
          days: forecastDays,
          now: now,
        ),
        hourly: HourlyForecast.listFromOpenWeather(forecastJson),
        fetchedAt: now,
      );
    });
  }

  Future<CurrentWeather> fetchCurrent({
    required double latitude,
    required double longitude,
  }) async {
    final json = await _get('/data/2.5/weather', latitude, longitude);
    return parseResponse(() => CurrentWeather.fromOpenWeather(json));
  }

  void close() => _client.close();

  Future<Map<String, dynamic>> _get(
    String path,
    double latitude,
    double longitude,
  ) async {
    if (!hasApiKey) throw missingApiKeyError;
    final uri = Uri.https(_host, path, {
      'lat': latitude.toStringAsFixed(4),
      'lon': longitude.toStringAsFixed(4),
      'units': 'metric',
      'appid': apiKey.trim(),
    });
    return getJson(_client, uri, timeout: timeout);
  }
}
