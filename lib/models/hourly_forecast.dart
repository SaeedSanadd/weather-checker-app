import 'current_weather.dart' show parseLocalTime;
import 'weather_condition.dart';

/// Forecast for one point in time. Values are metric (°C).
class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.condition,
    required this.precipitationChance,
  });

  /// From this app's own cache format (see [toJson]).
  factory HourlyForecast.fromJson(Map<String, dynamic> json) => HourlyForecast(
        time: DateTime.parse(json['time'] as String),
        temperature: (json['temperature'] as num).toDouble(),
        condition: WeatherCondition.fromJson(json['condition'] as Map<String, dynamic>),
        precipitationChance: (json['precipitationChance'] as num).toDouble(),
      );

  /// Wall-clock time at the forecast location (UTC-flagged, no zone applied).
  final DateTime time;

  /// Temperature in °C.
  final double temperature;

  final WeatherCondition condition;

  /// Probability of precipitation, 0.0–1.0.
  final double precipitationChance;

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'temperature': temperature,
        'condition': condition.toJson(),
        'precipitationChance': precipitationChance,
      };

  /// From Open-Meteo's `hourly` block (requested with `timezone=auto`):
  /// up to [hours] entries starting with the current hour.
  static List<HourlyForecast> listFromOpenMeteo(
    Map<String, dynamic> json, {
    int hours = 24,
  }) {
    final hourly = json['hourly'] as Map<String, dynamic>?;
    if (hourly == null) return const [];
    final times = (hourly['time'] as List<dynamic>).cast<String>();
    final current = json['current'] as Map<String, dynamic>?;
    final now = current == null ? null : parseLocalTime(current['time'] as String);
    final thisHour =
        now == null ? null : DateTime.utc(now.year, now.month, now.day, now.hour);

    List<Object?> column(String name) =>
        hourly[name] as List<dynamic>? ?? List<Object?>.filled(times.length, null);
    final temps = column('temperature_2m');
    final codes = column('weather_code');
    final rain = column('precipitation_probability');
    final isDay = column('is_day');

    final result = <HourlyForecast>[];
    for (var i = 0; i < times.length && result.length < hours; i++) {
      final time = parseLocalTime(times[i]);
      final temp = temps[i] as num?;
      if (temp == null || (thisHour != null && time.isBefore(thisHour))) continue;
      result.add(HourlyForecast(
        time: time,
        temperature: temp.toDouble(),
        condition: WeatherCondition.fromWmoCode(
          (codes[i] as num?)?.toInt() ?? -1,
          isNight: isDay[i] == 0,
        ),
        precipitationChance: ((rain[i] as num?) ?? 0) / 100,
      ));
    }
    return result;
  }

  /// From OpenWeather's 3-hourly `/data/2.5/forecast` response: the slots
  /// covering roughly the next [hours] hours.
  static List<HourlyForecast> listFromOpenWeather(
    Map<String, dynamic> json, {
    int hours = 24,
  }) {
    final city = json['city'] as Map<String, dynamic>? ?? const {};
    final offset = Duration(seconds: (city['timezone'] as num? ?? 0).toInt());
    final slots = (json['list'] as List<dynamic>? ?? const []).take(hours ~/ 3);

    return slots.map((raw) {
      final entry = raw as Map<String, dynamic>;
      final main = entry['main'] as Map<String, dynamic>;
      return HourlyForecast(
        time: DateTime.fromMillisecondsSinceEpoch(
          (entry['dt'] as num).toInt() * 1000,
          isUtc: true,
        ).add(offset),
        temperature: (main['temp'] as num).toDouble(),
        condition: WeatherCondition.fromOpenWeather(entry['weather']),
        precipitationChance: (entry['pop'] as num? ?? 0).toDouble(),
      );
    }).toList();
  }
}
