/// Broad weather category, used for icons and background colours.
enum ConditionGroup {
  thunderstorm,
  drizzle,
  rain,
  snow,
  atmosphere, // mist, fog, haze, dust, ...
  clear,
  clouds,
  unknown,
}

/// Specific weather condition, shared by every data provider. The text shown
/// for each type lives in the translation files (lib/l10n/app_*.arb).
enum ConditionType {
  clearSky(ConditionGroup.clear),
  mainlyClear(ConditionGroup.clear),
  partlyCloudy(ConditionGroup.clouds),
  mostlyCloudy(ConditionGroup.clouds),
  overcast(ConditionGroup.clouds),
  fog(ConditionGroup.atmosphere),
  rimeFog(ConditionGroup.atmosphere),
  mist(ConditionGroup.atmosphere),
  haze(ConditionGroup.atmosphere),
  smoke(ConditionGroup.atmosphere),
  dust(ConditionGroup.atmosphere),
  squalls(ConditionGroup.atmosphere),
  tornado(ConditionGroup.atmosphere),
  lightDrizzle(ConditionGroup.drizzle),
  drizzle(ConditionGroup.drizzle),
  heavyDrizzle(ConditionGroup.drizzle),
  freezingDrizzle(ConditionGroup.drizzle),
  lightRain(ConditionGroup.rain),
  rain(ConditionGroup.rain),
  heavyRain(ConditionGroup.rain),
  freezingRain(ConditionGroup.rain),
  sleet(ConditionGroup.snow),
  lightSnow(ConditionGroup.snow),
  snow(ConditionGroup.snow),
  heavySnow(ConditionGroup.snow),
  snowGrains(ConditionGroup.snow),
  lightShowers(ConditionGroup.rain),
  showers(ConditionGroup.rain),
  heavyShowers(ConditionGroup.rain),
  lightSnowShowers(ConditionGroup.snow),
  snowShowers(ConditionGroup.snow),
  thunderstorm(ConditionGroup.thunderstorm),
  thunderstormWithHail(ConditionGroup.thunderstorm),
  unknown(ConditionGroup.unknown);

  const ConditionType(this.group);

  final ConditionGroup group;

  /// From a WMO weather interpretation code, as used by Open-Meteo.
  /// See https://open-meteo.com/en/docs
  static ConditionType fromWmoCode(int code) => switch (code) {
        0 => clearSky,
        1 => mainlyClear,
        2 => partlyCloudy,
        3 => overcast,
        45 => fog,
        48 => rimeFog,
        51 => lightDrizzle,
        53 => drizzle,
        55 => heavyDrizzle,
        56 || 57 => freezingDrizzle,
        61 => lightRain,
        63 => rain,
        65 => heavyRain,
        66 || 67 => freezingRain,
        71 => lightSnow,
        73 => snow,
        75 => heavySnow,
        77 => snowGrains,
        80 => lightShowers,
        81 => showers,
        82 => heavyShowers,
        85 => lightSnowShowers,
        86 => snowShowers,
        95 => thunderstorm,
        96 || 99 => thunderstormWithHail,
        _ => unknown,
      };

  /// From an OpenWeather condition id.
  /// See https://openweathermap.org/weather-conditions
  static ConditionType fromOpenWeatherCode(int code) => switch (code) {
        >= 200 && < 300 => thunderstorm,
        300 => lightDrizzle,
        301 => drizzle,
        302 => heavyDrizzle,
        > 302 && < 400 => drizzle,
        500 => lightRain,
        501 => rain,
        >= 502 && <= 504 => heavyRain,
        511 => freezingRain,
        520 => lightShowers,
        521 => showers,
        522 || 531 => heavyShowers,
        600 => lightSnow,
        601 => snow,
        602 => heavySnow,
        >= 611 && <= 616 => sleet,
        620 => lightSnowShowers,
        621 || 622 => snowShowers,
        701 => mist,
        711 => smoke,
        721 => haze,
        731 || 751 || 761 || 762 => dust,
        741 => fog,
        771 => squalls,
        781 => tornado,
        800 => clearSky,
        801 => mainlyClear,
        802 => partlyCloudy,
        803 => mostlyCloudy,
        804 => overcast,
        _ => unknown,
      };
}

/// What the weather is doing, and whether it is night (for icon/colours).
class WeatherCondition {
  const WeatherCondition(this.type, {this.isNight = false});

  static const unknown = WeatherCondition(ConditionType.unknown);

  /// From the first entry of an OpenWeather `weather` array.
  factory WeatherCondition.fromOpenWeather(Object? weather) {
    if (weather is! List || weather.isEmpty) return unknown;
    final first = weather.first as Map<String, dynamic>;
    final code = (first['id'] as num?)?.toInt() ?? 0;
    final icon = first['icon'] as String? ?? '';
    return WeatherCondition(
      ConditionType.fromOpenWeatherCode(code),
      isNight: icon.endsWith('n'),
    );
  }

  /// From a WMO code, as used by Open-Meteo.
  factory WeatherCondition.fromWmoCode(int code, {bool isNight = false}) =>
      WeatherCondition(ConditionType.fromWmoCode(code), isNight: isNight);

  factory WeatherCondition.fromJson(Map<String, dynamic> json) =>
      WeatherCondition(
        ConditionType.values.asNameMap()[json['type']] ?? ConditionType.unknown,
        isNight: json['night'] == true,
      );

  final ConditionType type;
  final bool isNight;

  ConditionGroup get group => type.group;

  WeatherCondition asDaytime() => WeatherCondition(type);

  Map<String, dynamic> toJson() => {'type': type.name, 'night': isNight};

  @override
  bool operator ==(Object other) =>
      other is WeatherCondition && other.type == type && other.isNight == isNight;

  @override
  int get hashCode => Object.hash(type, isNight);
}
