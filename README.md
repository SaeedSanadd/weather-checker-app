# Weather Checker

A Flutter app that shows the weather where you are. It runs with no setup
using [Open-Meteo](https://open-meteo.com), which needs no API key. It
switches to the [OpenWeather API](https://openweathermap.org/api) when you
give it a key.

<p>
  <img src="docs/screenshot.png" alt="Weather Checker in English" width="300">
  <img src="docs/screenshot-ar.png" alt="Weather Checker in Arabic" width="300">
</p>

**What it does**

- Detects your location and shows the current temperature and conditions.
- Shows feels-like temperature, humidity, and wind speed and direction.
- Shows the next 24 hours, hour by hour, with chance of rain.
- Shows a 3-day forecast with highs and lows, conditions and chance of rain.
- Searches for any city by name and saves cities to switch between. Tap the
  place name at the top to open the list. Removing a city can be undone.
- Works in English and Arabic. Arabic uses a right-to-left layout. The
  language follows the device, or can be set in Settings.
- Works offline: the last report for each place is saved and shown, marked as
  out of date, when there is no connection.
- Remembers units, language, saved cities and the chosen place.
- Switches between °C/km/h and °F/mph in Settings. The default follows your
  device's region.
- Refreshes with pull-to-refresh or the refresh button.
- Explains failures clearly: location off or denied (with a shortcut to
  settings or city search), no internet, a rejected API key.

## Run it

1. Install Flutter 3.44 or newer. The app was tested with 3.50.3. See
   https://docs.flutter.dev/get-started/install.
2. Run:
   ```sh
   flutter pub get
   flutter run -d chrome --dart-define-from-file=env.json
   ```
   In VS Code, press **F5**.

Allow location access when the browser asks. On Windows, location services
must also be on: *Settings → Privacy & security → Location*.

### Get the Android APK

Every push to `main` builds a release APK on GitHub Actions
(`.github/workflows/build-apk.yml`), after running the analyzer and tests.
Open the latest run under **Actions → Build APK** and download the
`weather-checker-apk` artifact. To install it on a phone, allow installs from
unknown sources.

The APK is signed with a throwaway debug key made on each run, so a newer
build cannot install over an older one: uninstall the old app first. To build
with OpenWeather, add the key as a repository secret named
`OPENWEATHER_API_KEY`.

### Optional: use OpenWeather instead

1. Get a free key at https://home.openweathermap.org/api_keys. New keys can
   take up to about 2 hours to start working.
2. Put it in `env.json`. This file is git-ignored, so the key is not committed.
   ```json
   { "OPENWEATHER_API_KEY": "your-key-here" }
   ```
3. Run the app again. With a key it uses OpenWeather. With an empty key it
   uses Open-Meteo.

## How it works

| Piece | File |
| --- | --- |
| App entry, loading saved settings, choosing the data provider | `lib/main.dart` |
| App shell: theme, language and right-to-left | `lib/app.dart` |
| Main screen: loading, error and loaded states, refresh, offline fallback | `lib/screens/home_screen.dart` |
| City search screen | `lib/screens/search_screen.dart` |
| Saved settings and cities | `lib/state/app_settings.dart` |
| Provider interface and errors | `lib/services/weather_service.dart` |
| Open-Meteo client (default, keyless) | `lib/services/open_meteo_service.dart` |
| OpenWeather client (with API key) | `lib/services/open_weather_service.dart` |
| City search (Open-Meteo geocoding) | `lib/services/geocoding_service.dart` |
| Offline cache of the last report | `lib/services/weather_cache.dart` |
| Device storage | `lib/services/storage.dart` |
| Shared HTTP and JSON error handling | `lib/services/json_http.dart` |
| Device location, permission handling | `lib/services/location_service.dart` |
| Data models and parsing for both providers | `lib/models/` |
| Unit conversion and localized labels | `lib/utils/format.dart` |
| English and Arabic text | `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` |
| UI pieces, including the hourly strip and the locations and settings sheets | `lib/widgets/` |

**Open-Meteo (default)**

- One request to `GET /v1/forecast` returns current conditions, hourly and
  daily values. It is requested with `timezone=auto`, so hours and days
  follow the location's own clock and calendar.
- Conditions use WMO weather codes, which the app maps to descriptions and
  icons.
- Open-Meteo has no place names, so the city comes from BigDataCloud's free,
  keyless reverse geocoding, in the app's language. If that lookup fails, the
  weather still shows, under "Your location".
- City search uses Open-Meteo's keyless geocoding API, also in the app's
  language.
- Weather data by [Open-Meteo.com](https://open-meteo.com), licensed
  CC BY 4.0. The app credits it on screen.

**OpenWeather (with a key)**

- Current weather comes from `GET /data/2.5/weather`.
- The forecast comes from `GET /data/2.5/forecast`, which returns 40
  three-hour slots. The app groups them into days in the location's own time
  zone. Each day shows its lowest and highest temperatures, its highest
  chance of rain, and the condition nearest local noon. The hourly strip
  shows the first 24 hours of the same data, in 3-hour steps.

Both providers return metric data, and the app converts units on screen, so
switching °C/°F needs no new request. Location uses `LocationAccuracy.low`
(city level), which is plenty for weather and is faster than GPS.

## Tests

```sh
flutter test
```

The 95 tests cover parsing for both providers (current, hourly and daily),
weather code mapping, day grouping across time zones, unit conversion, API
error handling, city search, the offline cache, saved settings, choosing the
provider, the main screen states, saving and switching cities, offline mode,
and the Arabic right-to-left layout. They use fake HTTP responses, a fake
location and in-memory storage, so they need no network or API key.

After changing text in `lib/l10n/*.arb`, run `flutter gen-l10n` to
regenerate the translations.

## Note on the API key

`--dart-define` compiles an OpenWeather key into the app, so anyone with the
APK or web bundle can extract it. That is fine for a personal or demo
project. Before a public release, route requests through your own small
backend that holds the key. Open-Meteo needs no key, so this does not apply
to it.
