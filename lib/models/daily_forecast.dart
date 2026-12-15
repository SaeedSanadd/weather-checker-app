import 'dart:math' as math;

import 'current_weather.dart' show parseLocalTime;
import 'weather_condition.dart';

/// One day of forecast. Values are metric (°C, m/s).
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.precipitationChance,
  });

  /// From this app's own cache format (see [toJson]).
  factory DailyForecast.fromJson(Map<String, dynamic> json) => DailyForecast(
        date: DateTime.parse(json['date'] as String),
        tempMin: (json['tempMin'] as num).toDouble(),
        tempMax: (json['tempMax'] as num).toDouble(),
        condition: WeatherCondition.fromJson(json['condition'] as Map<String, dynamic>),
        humidity: (json['humidity'] as num).toInt(),
        windSpeed: (json['windSpeed'] as num).toDouble(),
        precipitationChance: (json['precipitationChance'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'tempMin': tempMin,
        'tempMax': tempMax,
        'condition': condition.toJson(),
        'humidity': humidity,
        'windSpeed': windSpeed,
        'precipitationChance': precipitationChance,
      };

  /// Calendar date at the forecast location. Only year/month/day are
  /// meaningful; the value is a UTC midnight so it carries no time zone.
  final DateTime date;

  /// Lowest and highest temperature expected during the day, in °C.
  final double tempMin;
  final double tempMax;

  /// Condition around midday, used as the day's headline.
  final WeatherCondition condition;

  /// Average relative humidity over the day, 0–100 %.
  final int humidity;

  /// Strongest wind expected during the day, in m/s.
  final double windSpeed;

  /// Highest probability of precipitation during the day, 0.0–1.0.
  final double precipitationChance;

  /// From Open-Meteo's `/v1/forecast` response (requested with
  /// `timezone=auto`, so dates are local to the forecast location).
  /// Returns up to [days] days, starting tomorrow.
  static List<DailyForecast> listFromOpenMeteo(
    Map<String, dynamic> json, {
    int days = 3,
  }) {
    final daily = json['daily'] as Map<String, dynamic>;
    final dates = (daily['time'] as List<dynamic>).cast<String>();
    final current = json['current'] as Map<String, dynamic>?;
    final today = current == null
        ? parseIsoDate(dates.first)
        : dateOnly(parseLocalTime(current['time'] as String));

    List<num?> column(String name) =>
        (daily[name] as List<dynamic>?)?.cast<num?>() ??
        List<num?>.filled(dates.length, null);
    final codes = column('weather_code');
    final highs = column('temperature_2m_max');
    final lows = column('temperature_2m_min');
    final rain = column('precipitation_probability_max');
    final wind = column('wind_speed_10m_max');
    final humidity = column('relative_humidity_2m_mean');

    final result = <DailyForecast>[];
    for (var i = 0; i < dates.length && result.length < days; i++) {
      final date = parseIsoDate(dates[i]);
      final high = highs[i], low = lows[i];
      if (!date.isAfter(today) || high == null || low == null) continue;
      result.add(DailyForecast(
        date: date,
        tempMin: low.toDouble(),
        tempMax: high.toDouble(),
        condition: WeatherCondition.fromWmoCode(codes[i]?.toInt() ?? -1),
        humidity: humidity[i]?.round() ?? 0,
        windSpeed: wind[i]?.toDouble() ?? 0,
        precipitationChance: (rain[i] ?? 0) / 100,
      ));
    }
    return result;
  }

  /// From OpenWeather's 3-hourly `/data/2.5/forecast` response: groups the
  /// slots into calendar days in the location's own time zone and returns
  /// up to [days] days, starting tomorrow. [now] defaults to the current time.
  static List<DailyForecast> listFromOpenWeather(
    Map<String, dynamic> json, {
    int days = 3,
    DateTime? now,
  }) {
    final city = json['city'] as Map<String, dynamic>? ?? const {};
    final offset = Duration(seconds: (city['timezone'] as num? ?? 0).toInt());
    final today = dateOnly((now ?? DateTime.now()).toUtc().add(offset));

    final slotsByDay = <DateTime, List<_Slot>>{};
    for (final raw in json['list'] as List<dynamic>? ?? const []) {
      final entry = raw as Map<String, dynamic>;
      final localTime = DateTime.fromMillisecondsSinceEpoch(
        (entry['dt'] as num).toInt() * 1000,
        isUtc: true,
      ).add(offset);
      final day = dateOnly(localTime);
      if (!day.isAfter(today)) continue;
      slotsByDay.putIfAbsent(day, () => []).add(_Slot(localTime, entry));
    }

    final sortedDays = slotsByDay.keys.toList()..sort();
    return [
      for (final day in sortedDays.take(days))
        _summarise(day, slotsByDay[day]!),
    ];
  }

  static DailyForecast _summarise(DateTime day, List<_Slot> slots) {
    var tempMin = double.infinity;
    var tempMax = double.negativeInfinity;
    var windMax = 0.0;
    var popMax = 0.0;
    var humiditySum = 0;

    for (final slot in slots) {
      final main = slot.json['main'] as Map<String, dynamic>;
      final temp = (main['temp'] as num).toDouble();
      tempMin = math.min(tempMin, (main['temp_min'] as num? ?? temp).toDouble());
      tempMax = math.max(tempMax, (main['temp_max'] as num? ?? temp).toDouble());
      humiditySum += (main['humidity'] as num? ?? 0).round();
      final wind = slot.json['wind'] as Map<String, dynamic>? ?? const {};
      windMax = math.max(windMax, (wind['speed'] as num? ?? 0).toDouble());
      popMax = math.max(popMax, (slot.json['pop'] as num? ?? 0).toDouble());
    }

    // The slot nearest local noon best represents "what the day is like".
    final midday = slots.reduce(
      (a, b) => a.minutesFromNoon <= b.minutesFromNoon ? a : b,
    );

    return DailyForecast(
      date: day,
      tempMin: tempMin,
      tempMax: tempMax,
      condition:
          WeatherCondition.fromOpenWeather(midday.json['weather']).asDaytime(),
      humidity: (humiditySum / slots.length).round(),
      windSpeed: windMax,
      precipitationChance: popMax,
    );
  }
}

/// Strips the time of day, keeping the calendar date as a UTC midnight.
DateTime dateOnly(DateTime t) => DateTime.utc(t.year, t.month, t.day);

/// Parses "2026-12-16" into a UTC-midnight calendar date.
DateTime parseIsoDate(String isoDate) => DateTime.parse('${isoDate}T00:00:00Z');

class _Slot {
  _Slot(this.localTime, this.json);

  final DateTime localTime;
  final Map<String, dynamic> json;

  int get minutesFromNoon =>
      (localTime.hour * 60 + localTime.minute - 12 * 60).abs();
}
