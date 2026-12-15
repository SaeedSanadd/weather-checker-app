import '../models/weather_report.dart';

/// A source of weather data. The app picks one at start-up (see main.dart).
abstract interface class WeatherService {
  /// Provider name, shown on screen for attribution.
  String get attribution;

  /// Fetches current conditions, hourly and [forecastDays]-day forecasts.
  ///
  /// When [placeName] is given (a saved city) it is used as the location
  /// name; otherwise the provider looks one up, in [languageCode] if it can.
  Future<WeatherReport> fetchReport({
    required double latitude,
    required double longitude,
    int forecastDays = 3,
    String? placeName,
    String languageCode = 'en',
  });
}

enum WeatherErrorKind {
  missingApiKey,
  invalidApiKey,
  rateLimited,
  network,
  timeout,
  server,
  badResponse,
}

/// A failed weather request. The UI shows a translated message chosen by
/// [kind]; [message] is the English detail, for logs and debugging.
class WeatherApiException implements Exception {
  const WeatherApiException(this.kind, this.message, {this.statusCode});

  final WeatherErrorKind kind;
  final String message;

  /// HTTP status, for [WeatherErrorKind.server].
  final int? statusCode;

  @override
  String toString() => 'WeatherApiException($kind): $message';
}
