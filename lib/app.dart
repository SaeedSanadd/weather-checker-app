import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'services/geocoding_service.dart';
import 'services/location_service.dart';
import 'services/weather_cache.dart';
import 'services/weather_service.dart';
import 'state/app_settings.dart';

class WeatherCheckerApp extends StatelessWidget {
  const WeatherCheckerApp({
    super.key,
    required this.settings,
    required this.weatherService,
    required this.locationProvider,
    required this.geocoding,
    required this.cache,
  });

  final AppSettings settings;
  final WeatherService weatherService;
  final LocationProvider locationProvider;
  final GeocodingService geocoding;
  final WeatherCache cache;

  @override
  Widget build(BuildContext context) {
    // Rebuilds when the language (or any other setting) changes.
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        locale: settings.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeListResolutionCallback: resolveLocale,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E88E5),
            brightness: Brightness.dark,
          ),
        ),
        home: HomeScreen(
          settings: settings,
          weatherService: weatherService,
          locationProvider: locationProvider,
          geocoding: geocoding,
          cache: cache,
        ),
      ),
    );
  }
}

/// The first of the device's preferred languages that the app supports,
/// otherwise English.
Locale resolveLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final locale in preferred ?? const <Locale>[]) {
    for (final candidate in supported) {
      if (candidate.languageCode == locale.languageCode) return candidate;
    }
  }
  return const Locale('en');
}
