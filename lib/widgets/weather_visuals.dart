import 'package:material_ui/material_ui.dart';

import '../models/weather_condition.dart';

/// Icon for a weather condition.
IconData weatherIcon(WeatherCondition condition) {
  final night = condition.isNight;
  return switch (condition.type) {
    ConditionType.clearSky || ConditionType.mainlyClear =>
      night ? Icons.nightlight_round : Icons.wb_sunny,
    ConditionType.partlyCloudy => night ? Icons.nights_stay : Icons.cloud_queue,
    ConditionType.tornado => Icons.tornado,
    ConditionType.squalls => Icons.air,
    ConditionType.sleet ||
    ConditionType.lightSnowShowers ||
    ConditionType.snowShowers =>
      Icons.cloudy_snowing,
    _ => switch (condition.group) {
        ConditionGroup.thunderstorm => Icons.thunderstorm,
        ConditionGroup.drizzle => Icons.grain,
        ConditionGroup.rain => Icons.umbrella,
        ConditionGroup.snow => Icons.ac_unit,
        ConditionGroup.atmosphere => Icons.foggy,
        ConditionGroup.clear => night ? Icons.nightlight_round : Icons.wb_sunny,
        ConditionGroup.clouds => Icons.cloud,
        ConditionGroup.unknown => Icons.cloud_queue,
      },
  };
}

/// Background gradient (top to bottom) for a condition. All gradients are
/// dark enough for white text. `null` gives the neutral app gradient.
List<Color> weatherGradient(WeatherCondition? condition) {
  if (condition == null) return const [Color(0xFF1E88E5), Color(0xFF0D47A1)];
  final night = condition.isNight;
  return switch (condition.group) {
    ConditionGroup.clear => night
        ? const [Color(0xFF0F2027), Color(0xFF2C5364)]
        : const [Color(0xFF1E88E5), Color(0xFF1565C0)],
    ConditionGroup.clouds || ConditionGroup.unknown => night
        ? const [Color(0xFF232526), Color(0xFF414345)]
        : const [Color(0xFF5C7A8A), Color(0xFF37474F)],
    ConditionGroup.drizzle || ConditionGroup.rain =>
      const [Color(0xFF3A6073), Color(0xFF16222A)],
    ConditionGroup.thunderstorm => const [Color(0xFF373B44), Color(0xFF1F1C2C)],
    ConditionGroup.snow => const [Color(0xFF5B7DB1), Color(0xFF3E5C8A)],
    ConditionGroup.atmosphere => const [Color(0xFF757F9A), Color(0xFF4B5468)],
  };
}
