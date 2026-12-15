import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/current_weather.dart';
import '../utils/format.dart';
import 'glass_card.dart';

/// Three tiles: feels-like temperature, humidity and wind.
class WeatherDetailsRow extends StatelessWidget {
  const WeatherDetailsRow({
    super.key,
    required this.weather,
    required this.format,
  });

  final CurrentWeather weather;
  final WeatherFormat format;

  @override
  Widget build(BuildContext context) {
    final l10n = format.l10n;
    final direction = weather.windDirection;
    final feelsDiff = weather.feelsLike - weather.temperature;

    return Row(
      children: [
        Expanded(
          child: _DetailTile(
            icon: Icons.thermostat,
            label: l10n.feelsLike,
            value: format.temperature(weather.feelsLike),
            valueIsTemperature: true,
            caption: feelsDiff <= -2
                ? l10n.feelsCooler
                : feelsDiff >= 2
                    ? l10n.feelsWarmer
                    : l10n.feelsSimilar,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DetailTile(
            icon: Icons.water_drop_outlined,
            label: l10n.humidity,
            value: '${weather.humidity}%',
            caption: weather.humidity < 30
                ? l10n.humidityDry
                : weather.humidity <= 60
                    ? l10n.humidityComfortable
                    : l10n.humidityHumid,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DetailTile(
            icon: Icons.air,
            label: l10n.wind,
            value: format.windSpeed(weather.windSpeed),
            caption: direction == null ? l10n.windCalm : format.windFrom(direction),
            // Arrow shows where the wind is blowing *to*. Compass directions
            // are not mirrored in right-to-left layouts.
            captionIcon: direction == null
                ? null
                : Transform.rotate(
                    angle: (direction + 180) * math.pi / 180,
                    child: const Icon(
                      Icons.navigation,
                      size: 12,
                      color: Colors.white70,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    this.valueIsTemperature = false,
    this.captionIcon,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final bool valueIsTemperature;
  final Widget? captionIcon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.white70),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(
                    color: Colors.white70,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              textDirection: valueIsTemperature ? TextDirection.ltr : null,
              style: text.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              if (captionIcon != null) ...[captionIcon!, const SizedBox(width: 3)],
              // Shrinks a long caption to fit rather than cutting it off.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    caption,
                    maxLines: 1,
                    style: text.bodySmall?.copyWith(color: Colors.white70),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
