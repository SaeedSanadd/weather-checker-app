import 'package:material_ui/material_ui.dart';

import '../models/hourly_forecast.dart';
import '../utils/format.dart';
import 'forecast_card.dart' show CardHeading, RainChance;
import 'glass_card.dart';
import 'weather_visuals.dart';

/// Horizontally scrolling forecast for the next 24 hours.
class HourlyForecastStrip extends StatelessWidget {
  const HourlyForecastStrip({
    super.key,
    required this.hours,
    required this.localNow,
    required this.format,
  });

  final List<HourlyForecast> hours;

  /// Wall-clock time at the location, to mark the current slot "Now".
  final DateTime localNow;
  final WeatherFormat format;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CardHeading(icon: Icons.schedule, label: format.l10n.next24Hours),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 108,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: hours.length,
              itemBuilder: (context, i) => _HourTile(
                hour: hours[i],
                isNow: _covers(hours, i, localNow),
                format: format,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Whether slot [i] (running until the next slot) contains [now].
  static bool _covers(List<HourlyForecast> hours, int i, DateTime now) {
    final start = hours[i].time;
    final end = i + 1 < hours.length
        ? hours[i + 1].time
        : start.add(const Duration(hours: 1));
    return !now.isBefore(start) && now.isBefore(end);
  }
}

class _HourTile extends StatelessWidget {
  const _HourTile({
    required this.hour,
    required this.isNow,
    required this.format,
  });

  final HourlyForecast hour;
  final bool isNow;
  final WeatherFormat format;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rainChance = (hour.precipitationChance * 100).round();

    return SizedBox(
      width: 64,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isNow ? format.l10n.now : format.hour(hour.time),
            maxLines: 1,
            overflow: TextOverflow.fade,
            softWrap: false,
            style: text.bodySmall?.copyWith(
              color: isNow ? Colors.white : Colors.white70,
              fontWeight: isNow ? FontWeight.w700 : null,
            ),
          ),
          Icon(weatherIcon(hour.condition), size: 26, color: Colors.white),
          SizedBox(
            height: 16,
            child: rainChance >= 10
                ? RainChance(percent: rainChance, format: format)
                : null,
          ),
          Text(
            format.temperature(hour.temperature),
            textDirection: TextDirection.ltr,
            style: text.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
