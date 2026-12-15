import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/units.dart';
import '../models/weather_condition.dart';

/// Makes [format] write 0-9 in every language. Flutter's Arabic date data
/// uses Arabic-Indic digits (٠-٩), but temperatures and percentages use
/// Western digits, so dates must match them.
DateFormat westernDigits(DateFormat format) => format..useNativeDigits = false;

double convertTemperature(double celsius, Units units) => switch (units) {
      Units.metric => celsius,
      Units.imperial => celsius * 9 / 5 + 32,
    };

/// Index of the nearest of the 8 compass points: 0 = N, 1 = NE, ... 7 = NW.
int compassIndex(int degrees) => ((degrees % 360) / 45).round() % 8;

/// Formats weather values for display in the current language and units.
class WeatherFormat {
  WeatherFormat({
    required this.l10n,
    required this.locale,
    required this.units,
  });

  factory WeatherFormat.of(BuildContext context, Units units) => WeatherFormat(
        l10n: AppLocalizations.of(context),
        locale: Localizations.localeOf(context).toString(),
        units: units,
      );

  final AppLocalizations l10n;

  /// intl locale name, e.g. "en" or "ar".
  final String locale;
  final Units units;

  /// e.g. "21°". The unit itself is shown in settings. Show it with
  /// `textDirection: TextDirection.ltr` so the ° stays after the number in
  /// right-to-left languages.
  String temperature(double celsius) =>
      '${convertTemperature(celsius, units).round()}°';

  /// Wind speed from m/s to "18 km/h" or "11 mph".
  String windSpeed(double metersPerSecond) => switch (units) {
        Units.metric => l10n.speedKmh((metersPerSecond * 3.6).round()),
        Units.imperial => l10n.speedMph((metersPerSecond * 2.236936).round()),
      };

  /// "from SW", in the current language.
  String windFrom(int degrees) => [
        l10n.windFromN,
        l10n.windFromNE,
        l10n.windFromE,
        l10n.windFromSE,
        l10n.windFromS,
        l10n.windFromSW,
        l10n.windFromW,
        l10n.windFromNW,
      ][compassIndex(degrees)];

  /// "Today", "Tomorrow" or the weekday name, relative to [today]. Both are
  /// calendar dates as produced by `dateOnly`.
  String dayLabel(DateTime date, DateTime today) {
    final days = date.difference(today).inDays;
    if (days == 0) return l10n.today;
    if (days == 1) return l10n.tomorrow;
    return DateFormat.EEEE(locale).format(date);
  }

  /// e.g. "Dec 16" / "16 ديسمبر".
  String shortDate(DateTime date) => westernDigits(DateFormat.MMMd(locale)).format(date);

  /// e.g. "3 PM" / "3 م", from a wall-clock time.
  String hour(DateTime wallClock) => westernDigits(DateFormat.j(locale)).format(wallClock);

  String condition(ConditionType type) => switch (type) {
        ConditionType.clearSky => l10n.conditionClearSky,
        ConditionType.mainlyClear => l10n.conditionMainlyClear,
        ConditionType.partlyCloudy => l10n.conditionPartlyCloudy,
        ConditionType.mostlyCloudy => l10n.conditionMostlyCloudy,
        ConditionType.overcast => l10n.conditionOvercast,
        ConditionType.fog => l10n.conditionFog,
        ConditionType.rimeFog => l10n.conditionRimeFog,
        ConditionType.mist => l10n.conditionMist,
        ConditionType.haze => l10n.conditionHaze,
        ConditionType.smoke => l10n.conditionSmoke,
        ConditionType.dust => l10n.conditionDust,
        ConditionType.squalls => l10n.conditionSqualls,
        ConditionType.tornado => l10n.conditionTornado,
        ConditionType.lightDrizzle => l10n.conditionLightDrizzle,
        ConditionType.drizzle => l10n.conditionDrizzle,
        ConditionType.heavyDrizzle => l10n.conditionHeavyDrizzle,
        ConditionType.freezingDrizzle => l10n.conditionFreezingDrizzle,
        ConditionType.lightRain => l10n.conditionLightRain,
        ConditionType.rain => l10n.conditionRain,
        ConditionType.heavyRain => l10n.conditionHeavyRain,
        ConditionType.freezingRain => l10n.conditionFreezingRain,
        ConditionType.sleet => l10n.conditionSleet,
        ConditionType.lightSnow => l10n.conditionLightSnow,
        ConditionType.snow => l10n.conditionSnow,
        ConditionType.heavySnow => l10n.conditionHeavySnow,
        ConditionType.snowGrains => l10n.conditionSnowGrains,
        ConditionType.lightShowers => l10n.conditionLightShowers,
        ConditionType.showers => l10n.conditionShowers,
        ConditionType.heavyShowers => l10n.conditionHeavyShowers,
        ConditionType.lightSnowShowers => l10n.conditionLightSnowShowers,
        ConditionType.snowShowers => l10n.conditionSnowShowers,
        ConditionType.thunderstorm => l10n.conditionThunderstorm,
        ConditionType.thunderstormWithHail => l10n.conditionThunderstormHail,
        ConditionType.unknown => l10n.conditionUnknown,
      };
}
