import 'weather_condition.dart';

/// Current conditions at the selected location.
///
/// Values are stored in metric units (°C, m/s); conversion to the user's
/// preferred units happens at display time, so switching °C/°F needs no new
/// network request.
class CurrentWeather {
  const CurrentWeather({
    required this.locationName,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.condition,
    required this.observedAt,
    required this.utcOffset,
  });

  /// From OpenWeather's `/data/2.5/weather` response (`units=metric`).
  factory CurrentWeather.fromOpenWeather(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>? ?? const {};
    final sys = json['sys'] as Map<String, dynamic>? ?? const {};
    final city = (json['name'] as String? ?? '').trim();
    final country = (sys['country'] as String? ?? '').trim();

    return CurrentWeather(
      locationName: [city, country].where((s) => s.isNotEmpty).join(', '),
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num? ?? main['temp'] as num).toDouble(),
      humidity: (main['humidity'] as num).round(),
      windSpeed: (wind['speed'] as num? ?? 0).toDouble(),
      windDirection: (wind['deg'] as num?)?.round(),
      condition: WeatherCondition.fromOpenWeather(json['weather']),
      observedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['dt'] as num).toInt() * 1000,
        isUtc: true,
      ),
      utcOffset: Duration(seconds: (json['timezone'] as num? ?? 0).toInt()),
    );
  }

  /// From Open-Meteo's `/v1/forecast` response, requested with
  /// `timezone=auto` and `wind_speed_unit=ms`. Open-Meteo has no place
  /// names, so [locationName] comes from elsewhere.
  factory CurrentWeather.fromOpenMeteo(
    Map<String, dynamic> json, {
    String locationName = '',
  }) {
    final current = json['current'] as Map<String, dynamic>;
    final offset =
        Duration(seconds: (json['utc_offset_seconds'] as num? ?? 0).toInt());
    final temperature = current['temperature_2m'] as num;

    return CurrentWeather(
      locationName: locationName,
      temperature: temperature.toDouble(),
      feelsLike: (current['apparent_temperature'] as num? ?? temperature).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).round(),
      windSpeed: (current['wind_speed_10m'] as num? ?? 0).toDouble(),
      windDirection: (current['wind_direction_10m'] as num?)?.round(),
      condition: WeatherCondition.fromWmoCode(
        (current['weather_code'] as num).toInt(),
        isNight: current['is_day'] == 0,
      ),
      observedAt: parseLocalTime(current['time'] as String).subtract(offset),
      utcOffset: offset,
    );
  }

  /// From this app's own cache format (see [toJson]).
  factory CurrentWeather.fromJson(Map<String, dynamic> json) => CurrentWeather(
        locationName: json['locationName'] as String,
        temperature: (json['temperature'] as num).toDouble(),
        feelsLike: (json['feelsLike'] as num).toDouble(),
        humidity: (json['humidity'] as num).toInt(),
        windSpeed: (json['windSpeed'] as num).toDouble(),
        windDirection: (json['windDirection'] as num?)?.toInt(),
        condition: WeatherCondition.fromJson(json['condition'] as Map<String, dynamic>),
        observedAt: DateTime.parse(json['observedAt'] as String),
        utcOffset: Duration(seconds: (json['utcOffsetSeconds'] as num).toInt()),
      );

  /// "City, CC". Empty when no place name is known.
  final String locationName;

  /// Air temperature in °C.
  final double temperature;

  /// Apparent ("feels like") temperature in °C.
  final double feelsLike;

  /// Relative humidity, 0–100 %.
  final int humidity;

  /// Wind speed in m/s.
  final double windSpeed;

  /// Direction the wind blows *from*, in degrees (0 = north). May be absent.
  final int? windDirection;

  final WeatherCondition condition;

  /// When the observation was taken (UTC).
  final DateTime observedAt;

  /// Offset of the location's time zone from UTC.
  final Duration utcOffset;

  CurrentWeather copyWith({String? locationName}) => CurrentWeather(
        locationName: locationName ?? this.locationName,
        temperature: temperature,
        feelsLike: feelsLike,
        humidity: humidity,
        windSpeed: windSpeed,
        windDirection: windDirection,
        condition: condition,
        observedAt: observedAt,
        utcOffset: utcOffset,
      );

  Map<String, dynamic> toJson() => {
        'locationName': locationName,
        'temperature': temperature,
        'feelsLike': feelsLike,
        'humidity': humidity,
        'windSpeed': windSpeed,
        'windDirection': windDirection,
        'condition': condition.toJson(),
        'observedAt': observedAt.toUtc().toIso8601String(),
        'utcOffsetSeconds': utcOffset.inSeconds,
      };
}

/// Parses an ISO local time without offset, such as Open-Meteo's
/// "2026-12-15T17:45", as wall-clock time (UTC-flagged, no zone applied).
DateTime parseLocalTime(String isoLocal) => DateTime.parse('${isoLocal}Z');
