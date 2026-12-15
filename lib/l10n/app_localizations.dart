import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather Checker'**
  String get appTitle;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @yourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get yourLocation;

  /// No description provided for @findingLocation.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get findingLocation;

  /// No description provided for @fetchingWeather.
  ///
  /// In en, this message translates to:
  /// **'Fetching the weather…'**
  String get fetchingWeather;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @chooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get chooseLocation;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @celsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius'**
  String get celsius;

  /// No description provided for @fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit'**
  String get fahrenheit;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get languageSystem;

  /// No description provided for @feelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like'**
  String get feelsLike;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @wind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// No description provided for @feelsCooler.
  ///
  /// In en, this message translates to:
  /// **'Cooler'**
  String get feelsCooler;

  /// No description provided for @feelsWarmer.
  ///
  /// In en, this message translates to:
  /// **'Warmer'**
  String get feelsWarmer;

  /// No description provided for @feelsSimilar.
  ///
  /// In en, this message translates to:
  /// **'About the same'**
  String get feelsSimilar;

  /// No description provided for @humidityDry.
  ///
  /// In en, this message translates to:
  /// **'Dry'**
  String get humidityDry;

  /// No description provided for @humidityComfortable.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get humidityComfortable;

  /// No description provided for @humidityHumid.
  ///
  /// In en, this message translates to:
  /// **'Humid'**
  String get humidityHumid;

  /// No description provided for @windCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get windCalm;

  /// No description provided for @windFromN.
  ///
  /// In en, this message translates to:
  /// **'from N'**
  String get windFromN;

  /// No description provided for @windFromNE.
  ///
  /// In en, this message translates to:
  /// **'from NE'**
  String get windFromNE;

  /// No description provided for @windFromE.
  ///
  /// In en, this message translates to:
  /// **'from E'**
  String get windFromE;

  /// No description provided for @windFromSE.
  ///
  /// In en, this message translates to:
  /// **'from SE'**
  String get windFromSE;

  /// No description provided for @windFromS.
  ///
  /// In en, this message translates to:
  /// **'from S'**
  String get windFromS;

  /// No description provided for @windFromSW.
  ///
  /// In en, this message translates to:
  /// **'from SW'**
  String get windFromSW;

  /// No description provided for @windFromW.
  ///
  /// In en, this message translates to:
  /// **'from W'**
  String get windFromW;

  /// No description provided for @windFromNW.
  ///
  /// In en, this message translates to:
  /// **'from NW'**
  String get windFromNW;

  /// No description provided for @speedKmh.
  ///
  /// In en, this message translates to:
  /// **'{speed} km/h'**
  String speedKmh(int speed);

  /// No description provided for @speedMph.
  ///
  /// In en, this message translates to:
  /// **'{speed} mph'**
  String speedMph(int speed);

  /// No description provided for @next24Hours.
  ///
  /// In en, this message translates to:
  /// **'Next 24 hours'**
  String get next24Hours;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @dailyForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day forecast} other{{count}-day forecast}}'**
  String dailyForecastTitle(int count);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @forecastUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Forecast unavailable right now.'**
  String get forecastUnavailable;

  /// No description provided for @rainChance.
  ///
  /// In en, this message translates to:
  /// **'{percent}% chance of rain'**
  String rainChance(int percent);

  /// No description provided for @highTemp.
  ///
  /// In en, this message translates to:
  /// **'High {temp}'**
  String highTemp(String temp);

  /// No description provided for @lowTemp.
  ///
  /// In en, this message translates to:
  /// **'Low {temp}'**
  String lowTemp(String temp);

  /// No description provided for @updatedFooter.
  ///
  /// In en, this message translates to:
  /// **'Updated {time} · Data from {source}'**
  String updatedFooter(String time, String source);

  /// No description provided for @staleData.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh, showing the last saved data.'**
  String get staleData;

  /// No description provided for @locationNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Location needed'**
  String get locationNeededTitle;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off. Turn them on, or search for a city.'**
  String get locationServiceOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied. Allow it to see the weather where you are, or search for a city.'**
  String get locationDenied;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked. Allow it in settings, or search for a city.'**
  String get locationBlocked;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Try again, or search for a city.'**
  String get locationUnavailable;

  /// No description provided for @noConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get noConnectionTitle;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the weather service. Check your internet connection.'**
  String get networkError;

  /// No description provided for @timeoutError.
  ///
  /// In en, this message translates to:
  /// **'The weather service took too long to respond. Please try again.'**
  String get timeoutError;

  /// No description provided for @apiKeyNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'API key needed'**
  String get apiKeyNeededTitle;

  /// No description provided for @missingApiKey.
  ///
  /// In en, this message translates to:
  /// **'No OpenWeather API key was provided. Add it to env.json (see README.md).'**
  String get missingApiKey;

  /// No description provided for @apiKeyRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'API key not accepted'**
  String get apiKeyRejectedTitle;

  /// No description provided for @invalidApiKey.
  ///
  /// In en, this message translates to:
  /// **'The weather service rejected the API key. New OpenWeather keys can take up to a couple of hours to activate.'**
  String get invalidApiKey;

  /// No description provided for @loadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the weather'**
  String get loadFailedTitle;

  /// No description provided for @rateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests to the weather service. Wait a minute and try again.'**
  String get rateLimited;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'The weather service returned an error (HTTP {code}).'**
  String serverError(int code);

  /// No description provided for @badResponse.
  ///
  /// In en, this message translates to:
  /// **'The weather service sent an unexpected response.'**
  String get badResponse;

  /// No description provided for @unexpectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get unexpectedTitle;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get unexpectedError;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get searchCity;

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @addCity.
  ///
  /// In en, this message translates to:
  /// **'Add a city'**
  String get addCity;

  /// No description provided for @removePlace.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removePlace(String name);

  /// No description provided for @placeRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String placeRemoved(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get searchHint;

  /// No description provided for @searchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 letters of a city name.'**
  String get searchPrompt;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No cities found.'**
  String get searchNoResults;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed. Check your internet connection.'**
  String get searchFailed;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSearch;

  /// No description provided for @conditionClearSky.
  ///
  /// In en, this message translates to:
  /// **'Clear sky'**
  String get conditionClearSky;

  /// No description provided for @conditionMainlyClear.
  ///
  /// In en, this message translates to:
  /// **'Mainly clear'**
  String get conditionMainlyClear;

  /// No description provided for @conditionPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get conditionPartlyCloudy;

  /// No description provided for @conditionMostlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Mostly cloudy'**
  String get conditionMostlyCloudy;

  /// No description provided for @conditionOvercast.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get conditionOvercast;

  /// No description provided for @conditionFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get conditionFog;

  /// No description provided for @conditionRimeFog.
  ///
  /// In en, this message translates to:
  /// **'Freezing fog'**
  String get conditionRimeFog;

  /// No description provided for @conditionMist.
  ///
  /// In en, this message translates to:
  /// **'Mist'**
  String get conditionMist;

  /// No description provided for @conditionHaze.
  ///
  /// In en, this message translates to:
  /// **'Haze'**
  String get conditionHaze;

  /// No description provided for @conditionSmoke.
  ///
  /// In en, this message translates to:
  /// **'Smoke'**
  String get conditionSmoke;

  /// No description provided for @conditionDust.
  ///
  /// In en, this message translates to:
  /// **'Dust'**
  String get conditionDust;

  /// No description provided for @conditionSqualls.
  ///
  /// In en, this message translates to:
  /// **'Squalls'**
  String get conditionSqualls;

  /// No description provided for @conditionTornado.
  ///
  /// In en, this message translates to:
  /// **'Tornado'**
  String get conditionTornado;

  /// No description provided for @conditionLightDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Light drizzle'**
  String get conditionLightDrizzle;

  /// No description provided for @conditionDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get conditionDrizzle;

  /// No description provided for @conditionHeavyDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Heavy drizzle'**
  String get conditionHeavyDrizzle;

  /// No description provided for @conditionFreezingDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Freezing drizzle'**
  String get conditionFreezingDrizzle;

  /// No description provided for @conditionLightRain.
  ///
  /// In en, this message translates to:
  /// **'Light rain'**
  String get conditionLightRain;

  /// No description provided for @conditionRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get conditionRain;

  /// No description provided for @conditionHeavyRain.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain'**
  String get conditionHeavyRain;

  /// No description provided for @conditionFreezingRain.
  ///
  /// In en, this message translates to:
  /// **'Freezing rain'**
  String get conditionFreezingRain;

  /// No description provided for @conditionSleet.
  ///
  /// In en, this message translates to:
  /// **'Sleet'**
  String get conditionSleet;

  /// No description provided for @conditionLightSnow.
  ///
  /// In en, this message translates to:
  /// **'Light snow'**
  String get conditionLightSnow;

  /// No description provided for @conditionSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get conditionSnow;

  /// No description provided for @conditionHeavySnow.
  ///
  /// In en, this message translates to:
  /// **'Heavy snow'**
  String get conditionHeavySnow;

  /// No description provided for @conditionSnowGrains.
  ///
  /// In en, this message translates to:
  /// **'Snow grains'**
  String get conditionSnowGrains;

  /// No description provided for @conditionLightShowers.
  ///
  /// In en, this message translates to:
  /// **'Light showers'**
  String get conditionLightShowers;

  /// No description provided for @conditionShowers.
  ///
  /// In en, this message translates to:
  /// **'Showers'**
  String get conditionShowers;

  /// No description provided for @conditionHeavyShowers.
  ///
  /// In en, this message translates to:
  /// **'Heavy showers'**
  String get conditionHeavyShowers;

  /// No description provided for @conditionLightSnowShowers.
  ///
  /// In en, this message translates to:
  /// **'Light snow showers'**
  String get conditionLightSnowShowers;

  /// No description provided for @conditionSnowShowers.
  ///
  /// In en, this message translates to:
  /// **'Snow showers'**
  String get conditionSnowShowers;

  /// No description provided for @conditionThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get conditionThunderstorm;

  /// No description provided for @conditionThunderstormHail.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm with hail'**
  String get conditionThunderstormHail;

  /// No description provided for @conditionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get conditionUnknown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
