import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'config.dart';
import 'models/units.dart';
import 'services/geocoding_service.dart';
import 'services/location_service.dart';
import 'services/open_meteo_service.dart';
import 'services/open_weather_service.dart';
import 'services/storage.dart';
import 'services/weather_cache.dart';
import 'services/weather_service.dart';
import 'state/app_settings.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  final store = SharedPreferencesStore();
  final settings = await AppSettings.load(
    store,
    defaultUnits: Units.forCountry(binding.platformDispatcher.locale.countryCode),
  );

  runApp(
    WeatherCheckerApp(
      settings: settings,
      weatherService: createWeatherService(openWeatherApiKey),
      locationProvider: const DeviceLocationProvider(),
      geocoding: GeocodingService(),
      cache: WeatherCache(store),
    ),
  );
}

/// OpenWeather when an API key is configured, otherwise the keyless
/// Open-Meteo, so the app works out of the box.
WeatherService createWeatherService(String openWeatherKey) =>
    openWeatherKey.trim().isEmpty
        ? OpenMeteoService()
        : OpenWeatherService(apiKey: openWeatherKey);
