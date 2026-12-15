import 'package:material_ui/material_ui.dart';

import '../models/current_weather.dart';
import '../utils/format.dart';
import 'weather_visuals.dart';

/// The headline: condition icon, big temperature and description.
class CurrentWeatherView extends StatelessWidget {
  const CurrentWeatherView({
    super.key,
    required this.weather,
    required this.format,
  });

  final CurrentWeather weather;
  final WeatherFormat format;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(weatherIcon(weather.condition), size: 88, color: Colors.white),
        const SizedBox(height: 8),
        Text(
          format.temperature(weather.temperature),
          textDirection: TextDirection.ltr,
          style: text.displayLarge?.copyWith(
            fontSize: 96,
            fontWeight: FontWeight.w200,
            height: 1,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          format.condition(weather.condition.type),
          textAlign: TextAlign.center,
          style: text.titleLarge?.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}
