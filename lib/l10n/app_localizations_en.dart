// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Weather Checker';

  @override
  String get currentLocation => 'Current location';

  @override
  String get yourLocation => 'Your location';

  @override
  String get findingLocation => 'Finding your location…';

  @override
  String get fetchingWeather => 'Fetching the weather…';

  @override
  String get refresh => 'Refresh';

  @override
  String get chooseLocation => 'Choose location';

  @override
  String get settings => 'Settings';

  @override
  String get units => 'Units';

  @override
  String get celsius => 'Celsius';

  @override
  String get fahrenheit => 'Fahrenheit';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Device';

  @override
  String get feelsLike => 'Feels like';

  @override
  String get humidity => 'Humidity';

  @override
  String get wind => 'Wind';

  @override
  String get feelsCooler => 'Cooler';

  @override
  String get feelsWarmer => 'Warmer';

  @override
  String get feelsSimilar => 'About the same';

  @override
  String get humidityDry => 'Dry';

  @override
  String get humidityComfortable => 'Comfortable';

  @override
  String get humidityHumid => 'Humid';

  @override
  String get windCalm => 'Calm';

  @override
  String get windFromN => 'from N';

  @override
  String get windFromNE => 'from NE';

  @override
  String get windFromE => 'from E';

  @override
  String get windFromSE => 'from SE';

  @override
  String get windFromS => 'from S';

  @override
  String get windFromSW => 'from SW';

  @override
  String get windFromW => 'from W';

  @override
  String get windFromNW => 'from NW';

  @override
  String speedKmh(int speed) {
    return '$speed km/h';
  }

  @override
  String speedMph(int speed) {
    return '$speed mph';
  }

  @override
  String get next24Hours => 'Next 24 hours';

  @override
  String get now => 'Now';

  @override
  String dailyForecastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day forecast',
      one: '1-day forecast',
    );
    return '$_temp0';
  }

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get forecastUnavailable => 'Forecast unavailable right now.';

  @override
  String rainChance(int percent) {
    return '$percent% chance of rain';
  }

  @override
  String highTemp(String temp) {
    return 'High $temp';
  }

  @override
  String lowTemp(String temp) {
    return 'Low $temp';
  }

  @override
  String updatedFooter(String time, String source) {
    return 'Updated $time · Data from $source';
  }

  @override
  String get staleData => 'Couldn\'t refresh, showing the last saved data.';

  @override
  String get locationNeededTitle => 'Location needed';

  @override
  String get locationServiceOff =>
      'Location services are turned off. Turn them on, or search for a city.';

  @override
  String get locationDenied =>
      'Location permission was denied. Allow it to see the weather where you are, or search for a city.';

  @override
  String get locationBlocked =>
      'Location permission is blocked. Allow it in settings, or search for a city.';

  @override
  String get locationUnavailable =>
      'Couldn\'t get your location. Try again, or search for a city.';

  @override
  String get noConnectionTitle => 'No connection';

  @override
  String get networkError =>
      'Couldn\'t reach the weather service. Check your internet connection.';

  @override
  String get timeoutError =>
      'The weather service took too long to respond. Please try again.';

  @override
  String get apiKeyNeededTitle => 'API key needed';

  @override
  String get missingApiKey =>
      'No OpenWeather API key was provided. Add it to env.json (see README.md).';

  @override
  String get apiKeyRejectedTitle => 'API key not accepted';

  @override
  String get invalidApiKey =>
      'The weather service rejected the API key. New OpenWeather keys can take up to a couple of hours to activate.';

  @override
  String get loadFailedTitle => 'Couldn\'t load the weather';

  @override
  String get rateLimited =>
      'Too many requests to the weather service. Wait a minute and try again.';

  @override
  String serverError(int code) {
    return 'The weather service returned an error (HTTP $code).';
  }

  @override
  String get badResponse => 'The weather service sent an unexpected response.';

  @override
  String get unexpectedTitle => 'Something went wrong';

  @override
  String get unexpectedError =>
      'An unexpected error occurred. Please try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get openSettings => 'Open settings';

  @override
  String get searchCity => 'Search for a city';

  @override
  String get locations => 'Locations';

  @override
  String get addCity => 'Add a city';

  @override
  String removePlace(String name) {
    return 'Remove $name';
  }

  @override
  String placeRemoved(String name) {
    return '$name removed';
  }

  @override
  String get undo => 'Undo';

  @override
  String get searchHint => 'Search for a city';

  @override
  String get searchPrompt => 'Type at least 2 letters of a city name.';

  @override
  String get searchNoResults => 'No cities found.';

  @override
  String get searchFailed => 'Search failed. Check your internet connection.';

  @override
  String get clearSearch => 'Clear';

  @override
  String get conditionClearSky => 'Clear sky';

  @override
  String get conditionMainlyClear => 'Mainly clear';

  @override
  String get conditionPartlyCloudy => 'Partly cloudy';

  @override
  String get conditionMostlyCloudy => 'Mostly cloudy';

  @override
  String get conditionOvercast => 'Overcast';

  @override
  String get conditionFog => 'Fog';

  @override
  String get conditionRimeFog => 'Freezing fog';

  @override
  String get conditionMist => 'Mist';

  @override
  String get conditionHaze => 'Haze';

  @override
  String get conditionSmoke => 'Smoke';

  @override
  String get conditionDust => 'Dust';

  @override
  String get conditionSqualls => 'Squalls';

  @override
  String get conditionTornado => 'Tornado';

  @override
  String get conditionLightDrizzle => 'Light drizzle';

  @override
  String get conditionDrizzle => 'Drizzle';

  @override
  String get conditionHeavyDrizzle => 'Heavy drizzle';

  @override
  String get conditionFreezingDrizzle => 'Freezing drizzle';

  @override
  String get conditionLightRain => 'Light rain';

  @override
  String get conditionRain => 'Rain';

  @override
  String get conditionHeavyRain => 'Heavy rain';

  @override
  String get conditionFreezingRain => 'Freezing rain';

  @override
  String get conditionSleet => 'Sleet';

  @override
  String get conditionLightSnow => 'Light snow';

  @override
  String get conditionSnow => 'Snow';

  @override
  String get conditionHeavySnow => 'Heavy snow';

  @override
  String get conditionSnowGrains => 'Snow grains';

  @override
  String get conditionLightShowers => 'Light showers';

  @override
  String get conditionShowers => 'Showers';

  @override
  String get conditionHeavyShowers => 'Heavy showers';

  @override
  String get conditionLightSnowShowers => 'Light snow showers';

  @override
  String get conditionSnowShowers => 'Snow showers';

  @override
  String get conditionThunderstorm => 'Thunderstorm';

  @override
  String get conditionThunderstormHail => 'Thunderstorm with hail';

  @override
  String get conditionUnknown => 'Unknown';
}
