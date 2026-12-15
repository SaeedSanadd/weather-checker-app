import 'package:material_ui/material_ui.dart';

import '../models/daily_forecast.dart';
import '../utils/format.dart';
import 'glass_card.dart';
import 'weather_visuals.dart';

/// The daily forecast: one row per day with condition, rain chance and
/// high / low temperatures.
class ForecastCard extends StatelessWidget {
  const ForecastCard({
    super.key,
    required this.days,
    required this.today,
    required this.format,
  });

  final List<DailyForecast> days;
  final DateTime today;
  final WeatherFormat format;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeading(
            icon: Icons.calendar_today,
            label: format.l10n.dailyForecastTitle(days.isEmpty ? 3 : days.length),
          ),
          if (days.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                format.l10n.forecastUnavailable,
                style: text.bodyMedium?.copyWith(color: Colors.white70),
              ),
            ),
          for (final (index, day) in days.indexed) ...[
            if (index > 0) const Divider(height: 1, color: Colors.white24),
            _ForecastRow(day: day, today: today, format: format),
          ],
        ],
      ),
    );
  }
}

/// Small upper-case heading with an icon, used at the top of cards.
class CardHeading extends StatelessWidget {
  const CardHeading({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white70),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label.toUpperCase(),
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white70,
                  letterSpacing: 0.8,
                ),
          ),
        ),
      ],
    );
  }
}

class _ForecastRow extends StatelessWidget {
  const _ForecastRow({
    required this.day,
    required this.today,
    required this.format,
  });

  final DailyForecast day;
  final DateTime today;
  final WeatherFormat format;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rainChance = (day.precipitationChance * 100).round();
    final high = format.temperature(day.tempMax);
    final low = format.temperature(day.tempMin);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  format.dayLabel(day.date, today),
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  style: text.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  format.shortDate(day.date),
                  style: text.bodySmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          Icon(weatherIcon(day.condition), size: 28, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  format.condition(day.condition.type),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(color: Colors.white),
                ),
                if (rainChance >= 10) RainChance(percent: rainChance, format: format),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            high,
            textDirection: TextDirection.ltr,
            semanticsLabel: format.l10n.highTemp(high),
            style: text.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            low,
            textDirection: TextDirection.ltr,
            semanticsLabel: format.l10n.lowTemp(low),
            style: text.titleMedium?.copyWith(color: Colors.white60),
          ),
        ],
      ),
    );
  }
}

/// Blue drop + "40%".
class RainChance extends StatelessWidget {
  const RainChance({super.key, required this.percent, required this.format});

  final int percent;
  final WeatherFormat format;

  static const color = Color(0xFF90CAF9);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.water_drop, size: 12, color: color),
        const SizedBox(width: 2),
        Text(
          '$percent%',
          semanticsLabel: format.l10n.rainChance(percent),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    );
  }
}
