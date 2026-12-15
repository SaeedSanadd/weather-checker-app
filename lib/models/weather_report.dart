import 'current_weather.dart';
import 'daily_forecast.dart';
import 'hourly_forecast.dart';

/// Everything the home screen shows for one location.
class WeatherReport {
  const WeatherReport({
    required this.current,
    required this.forecast,
    required this.fetchedAt,
    this.hourly = const [],
  });

  /// From this app's own cache format (see [toJson]).
  factory WeatherReport.fromJson(Map<String, dynamic> json) => WeatherReport(
        current: CurrentWeather.fromJson(json['current'] as Map<String, dynamic>),
        forecast: [
          for (final d in json['forecast'] as List<dynamic>)
            DailyForecast.fromJson(d as Map<String, dynamic>),
        ],
        hourly: [
          for (final h in json['hourly'] as List<dynamic>? ?? const [])
            HourlyForecast.fromJson(h as Map<String, dynamic>),
        ],
        fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      );

  final CurrentWeather current;

  /// Upcoming days, starting tomorrow.
  final List<DailyForecast> forecast;

  /// Upcoming hours, starting around now.
  final List<HourlyForecast> hourly;

  /// When the data was fetched (device clock).
  final DateTime fetchedAt;

  /// Wall-clock time at the weather location when the data was fetched.
  DateTime get localNow => fetchedAt.toUtc().add(current.utcOffset);

  /// Today's date at the weather location, for labelling forecast days.
  DateTime get localToday => dateOnly(localNow);

  WeatherReport withLocationName(String name) => WeatherReport(
        current: current.copyWith(locationName: name),
        forecast: forecast,
        hourly: hourly,
        fetchedAt: fetchedAt,
      );

  Map<String, dynamic> toJson() => {
        'current': current.toJson(),
        'forecast': [for (final d in forecast) d.toJson()],
        'hourly': [for (final h in hourly) h.toJson()],
        'fetchedAt': fetchedAt.toUtc().toIso8601String(),
      };
}
