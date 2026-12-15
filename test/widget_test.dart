import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_checker_app/app.dart';
import 'package:weather_checker_app/main.dart';
import 'package:weather_checker_app/models/place.dart';
import 'package:weather_checker_app/models/units.dart';
import 'package:weather_checker_app/screens/home_screen.dart';
import 'package:weather_checker_app/screens/search_screen.dart';
import 'package:weather_checker_app/services/geocoding_service.dart';
import 'package:weather_checker_app/services/location_service.dart';
import 'package:weather_checker_app/services/open_meteo_service.dart';
import 'package:weather_checker_app/services/open_weather_service.dart';
import 'package:weather_checker_app/services/storage.dart';
import 'package:weather_checker_app/services/weather_cache.dart';
import 'package:weather_checker_app/services/weather_service.dart';
import 'package:weather_checker_app/state/app_settings.dart';
import 'package:weather_checker_app/widgets/current_weather_view.dart';
import 'package:weather_checker_app/widgets/forecast_card.dart';
import 'package:weather_checker_app/widgets/hourly_forecast_strip.dart';
import 'package:weather_checker_app/widgets/status_views.dart';
import 'package:weather_checker_app/widgets/weather_details_row.dart';

import 'fixtures.dart';

class FakeLocationProvider implements LocationProvider {
  FakeLocationProvider({this.error});

  LocationException? error;
  int calls = 0;

  @override
  Future<Coordinates> currentLocation() async {
    calls++;
    if (error != null) throw error!;
    return const Coordinates(51.5072, -0.1276);
  }

  @override
  Future<bool> openSettingsFor(LocationIssue issue) async => false;
}

http.Response _json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

OpenWeatherService _fakeOpenWeather({String apiKey = 'test-key', int status = 200}) =>
    OpenWeatherService(
      apiKey: apiKey,
      clock: () => fixtureNow,
      client: MockClient((request) async {
        if (status != 200) return http.Response('{"cod":$status}', status);
        return _json(request.url.path.endsWith('/weather')
            ? currentWeatherJson()
            : forecastJson());
      }),
    );

/// Open-Meteo with BigDataCloud names; records every request in [requests].
/// While [offline] is set, every request fails as if there were no network.
class FakeOpenMeteo {
  final requests = <Uri>[];
  bool offline = false;

  late final service = OpenMeteoService(
    clock: () => fixtureNow,
    client: MockClient((request) async {
      requests.add(request.url);
      if (offline) throw http.ClientException('offline');
      return _json(request.url.host == 'api.bigdatacloud.net'
          ? bigDataCloudJson()
          : openMeteoJson());
    }),
  );

  Iterable<Uri> get forecastRequests =>
      requests.where((u) => u.host == 'api.open-meteo.com');
  Iterable<Uri> get placeNameRequests =>
      requests.where((u) => u.host == 'api.bigdatacloud.net');
}

GeocodingService _fakeGeocoding({Object? body, bool offline = false}) =>
    GeocodingService(
      client: MockClient((_) async {
        if (offline) throw http.ClientException('offline');
        return _json(body ?? geocodingJson());
      }),
    );

final _alexandria = Place.fromOpenMeteoGeocoding(
  (geocodingJson()['results'] as List).first as Map<String, dynamic>,
);

Finder _inside(Type widgetType, Finder finder) =>
    find.descendant(of: find.byType(widgetType), matching: finder);

/// The text in the app bar's location button.
Finder _title(String text) => _inside(AppBar, find.text(text));

Future<AppSettings> _pumpApp(
  WidgetTester tester, {
  WeatherService? service,
  LocationProvider? location,
  AppSettings? settings,
  GeocodingService? geocoding,
  WeatherCache? cache,
}) async {
  // A phone-sized screen tall enough to show the whole forecast.
  tester.view.physicalSize = const Size(420, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  settings ??= AppSettings(store: MemoryStore());
  await tester.pumpWidget(
    WeatherCheckerApp(
      settings: settings,
      weatherService: service ?? _fakeOpenWeather(),
      locationProvider: location ?? FakeLocationProvider(),
      geocoding: geocoding ?? _fakeGeocoding(),
      cache: cache ?? WeatherCache(MemoryStore()),
    ),
  );
  await tester.pumpAndSettle();
  return settings;
}

/// Opens the settings sheet, taps [option] and closes the sheet again.
Future<void> _chooseSetting(WidgetTester tester, String option) async {
  await tester.tap(find.byIcon(Icons.tune));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option));
  await tester.pumpAndSettle();
  await tester.tapAt(const Offset(200, 40)); // the barrier above the sheet
  await tester.pumpAndSettle();
}

/// Types [query] into the search screen and waits for the results.
Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pump(const Duration(milliseconds: 500)); // debounce
  await tester.pumpAndSettle();
}

void main() {
  test('uses Open-Meteo without a key and OpenWeather with one', () {
    expect(createWeatherService(''), isA<OpenMeteoService>());
    expect(createWeatherService('  '), isA<OpenMeteoService>());
    expect(createWeatherService('abc123'), isA<OpenWeatherService>());
  });

  test('follows the first supported device language, else English', () {
    const supported = [Locale('en'), Locale('ar')];
    expect(resolveLocale([const Locale('fr'), const Locale('ar', 'EG')], supported),
        const Locale('ar'));
    expect(resolveLocale([const Locale('en', 'US')], supported), const Locale('en'));
    expect(resolveLocale([const Locale('fr')], supported), const Locale('en'));
    expect(resolveLocale(null, supported), const Locale('en'));
  });

  group('home screen', () {
    testWidgets('shows current weather, hours and days (OpenWeather)', (tester) async {
      await _pumpApp(tester);

      expect(_title('London, GB'), findsOneWidget);
      expect(_inside(CurrentWeatherView, find.text('8°')), findsOneWidget);
      expect(_inside(CurrentWeatherView, find.text('Mostly cloudy')), findsOneWidget);

      expect(_inside(WeatherDetailsRow, find.text('6°')), findsOneWidget); // feels like
      expect(_inside(WeatherDetailsRow, find.text('72%')), findsOneWidget);
      expect(_inside(WeatherDetailsRow, find.text('15 km/h')), findsOneWidget); // 4.1 m/s
      expect(_inside(WeatherDetailsRow, find.text('from SW')), findsOneWidget);

      // 3-hourly slots from 12:00; "now" (10:00) is before the first one.
      expect(_inside(HourlyForecastStrip, find.text('NEXT 24 HOURS')), findsOneWidget);
      expect(_inside(HourlyForecastStrip, find.text('12 PM')), findsOneWidget);
      expect(_inside(HourlyForecastStrip, find.text('3 PM')), findsOneWidget);
      expect(_inside(HourlyForecastStrip, find.text('Now')), findsNothing);

      expect(_inside(ForecastCard, find.text('3-DAY FORECAST')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('Tomorrow')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('Thursday')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('Friday')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('Light rain')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('65%')), findsOneWidget); // rain chance
      expect(_inside(ForecastCard, find.text('12°')), findsOneWidget); // tomorrow's high
      expect(_inside(ForecastCard, find.text('3°')), findsOneWidget); // tomorrow's low
      expect(find.textContaining('Data from OpenWeather'), findsOneWidget);
    });

    testWidgets('shows current weather, hours and days (Open-Meteo, no key)', (tester) async {
      final api = FakeOpenMeteo();
      await _pumpApp(tester, service: api.service);

      expect(_title('Cairo, EG'), findsOneWidget);
      expect(_inside(CurrentWeatherView, find.text('21°')), findsOneWidget);
      expect(_inside(CurrentWeatherView, find.text('Partly cloudy')), findsOneWidget);
      expect(_inside(WeatherDetailsRow, find.text('19°')), findsOneWidget);
      expect(_inside(WeatherDetailsRow, find.text('48%')), findsOneWidget);
      expect(_inside(WeatherDetailsRow, find.text('13 km/h')), findsOneWidget); // 3.6 m/s
      expect(_inside(WeatherDetailsRow, find.text('from NW')), findsOneWidget);

      // Hourly from 12:00 local, which is "now" at the location.
      expect(_inside(HourlyForecastStrip, find.text('Now')), findsOneWidget);
      expect(_inside(HourlyForecastStrip, find.text('22°')), findsOneWidget);
      expect(_inside(HourlyForecastStrip, find.text('1 PM')), findsOneWidget);
      expect(_inside(HourlyForecastStrip, find.text('23°')), findsOneWidget);
      expect(_inside(HourlyForecastStrip, find.text('70%')), findsOneWidget); // 2 PM

      expect(_inside(ForecastCard, find.text('Tomorrow')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('Light rain')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('80%')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('Clear sky')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('Thunderstorm')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('23°')), findsOneWidget); // Thursday's high
      expect(find.textContaining('Data from Open-Meteo.com'), findsOneWidget);

      expect(api.placeNameRequests.single.queryParameters['localityLanguage'], 'en');
    });

    testWidgets('°F from the settings sheet converts everything and is saved', (tester) async {
      final store = MemoryStore();
      final settings = await _pumpApp(tester, settings: AppSettings(store: store));

      await _chooseSetting(tester, '°F');

      expect(settings.units, Units.imperial);
      expect(_inside(CurrentWeatherView, find.text('47°')), findsOneWidget); // 8.3 °C
      expect(_inside(WeatherDetailsRow, find.text('43°')), findsOneWidget); // 6.1 °C
      expect(_inside(WeatherDetailsRow, find.text('9 mph')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('54°')), findsOneWidget); // 12 °C
      expect(_inside(HourlyForecastStrip, find.text('32°')), findsOneWidget); // 0 °C
      expect(find.text('8°'), findsNothing);

      expect((await AppSettings.load(store)).units, Units.imperial);
    });

    testWidgets('explains a denied location permission and retries', (tester) async {
      final location = FakeLocationProvider(
        error: const LocationException(
          LocationIssue.permissionDeniedForever,
          'Location permission is blocked.',
        ),
      );
      await _pumpApp(tester, location: location);

      expect(find.text('Location needed'), findsOneWidget);
      expect(
        find.text('Location permission is blocked. Allow it in settings, or search for a city.'),
        findsOneWidget,
      );
      expect(find.text('Open settings'), findsOneWidget);
      expect(find.text('Search for a city'), findsOneWidget);

      location.error = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(location.calls, 2);
      expect(_title('London, GB'), findsOneWidget);
    });

    testWidgets('OpenWeather without a key asks for one', (tester) async {
      await _pumpApp(tester, service: _fakeOpenWeather(apiKey: ''));

      expect(find.text('API key needed'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('reports a rejected API key', (tester) async {
      await _pumpApp(tester, service: _fakeOpenWeather(status: 401));
      expect(find.text('API key not accepted'), findsOneWidget);
    });
  });

  group('offline', () {
    testWidgets('shows the saved report when the network is down', (tester) async {
      final store = MemoryStore();
      final api = FakeOpenMeteo();

      // First launch, online: the report is cached.
      await _pumpApp(tester, service: api.service, cache: WeatherCache(store));
      expect(_title('Cairo, EG'), findsOneWidget);
      await tester.pumpWidget(const SizedBox()); // close the app

      // Second launch, offline: the cached report plus a notice.
      api.offline = true;
      await _pumpApp(tester, service: api.service, cache: WeatherCache(store));

      expect(_title('Cairo, EG'), findsOneWidget);
      expect(_inside(CurrentWeatherView, find.text('21°')), findsOneWidget);
      expect(_inside(HourlyForecastStrip, find.text('Now')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('Tomorrow')), findsOneWidget);
      expect(
        _inside(StaleDataBanner, find.textContaining("Couldn't refresh")),
        findsOneWidget,
      );
      expect(find.textContaining('Check your internet connection'), findsOneWidget);

      // Back online: pull to refresh clears the notice.
      api.offline = false;
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(find.byType(StaleDataBanner), findsNothing);
      expect(_inside(CurrentWeatherView, find.text('21°')), findsOneWidget);
    });

    testWidgets('without saved data, explains there is no connection', (tester) async {
      final api = FakeOpenMeteo()..offline = true;
      await _pumpApp(tester, service: api.service);

      expect(find.text('No connection'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('a cached report is shown at once, before fresh data arrives', (tester) async {
      final store = MemoryStore();
      final cache = WeatherCache(store);
      final api = FakeOpenMeteo();
      await cache.save(
        null,
        await api.service.fetchReport(latitude: 0, longitude: 0),
      );

      // A location lookup that never finishes: only the cache can show data.
      tester.view.physicalSize = const Size(420, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WeatherCheckerApp(
          settings: AppSettings(store: store),
          weatherService: api.service,
          locationProvider: _NeverLocation(),
          geocoding: _fakeGeocoding(),
          cache: cache,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(_title('Cairo, EG'), findsOneWidget);
      expect(_inside(CurrentWeatherView, find.text('21°')), findsOneWidget);
      expect(find.byType(LoadingView), findsNothing);
    });
  });

  group('cities', () {
    testWidgets('search, save and switch between cities', (tester) async {
      final api = FakeOpenMeteo();
      final cache = WeatherCache(MemoryStore());
      final settings = await _pumpApp(tester, service: api.service, cache: cache);
      expect(_title('Cairo, EG'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.text('Type at least 2 letters of a city name.'), findsOneWidget);

      await _search(tester, 'Alexandria');
      expect(find.text('Alexandria, EG'), findsOneWidget);
      expect(find.text('Egypt'), findsOneWidget);
      expect(find.text('Alexandria, US'), findsOneWidget);
      expect(find.text('Virginia, United States'), findsOneWidget);

      api.requests.clear();
      await tester.tap(find.text('Alexandria, EG'));
      await tester.pumpAndSettle();

      // Back home, showing the chosen city, which is now saved.
      expect(find.byType(SearchScreen), findsNothing);
      expect(_title('Alexandria, EG'), findsOneWidget);
      expect(settings.places, [_alexandria]);
      expect(settings.selected, _alexandria);
      expect(api.forecastRequests.single.queryParameters['latitude'], '31.2018');
      expect(api.placeNameRequests, isEmpty); // the saved name is used
      expect(await cache.load(_alexandria), isNotNull);

      // The title opens the list of places; go back to the current location.
      await tester.tap(_title('Alexandria, EG'));
      await tester.pumpAndSettle();
      expect(find.text('Locations'), findsOneWidget);
      expect(find.text('Current location'), findsOneWidget);
      expect(find.text('Add a city'), findsOneWidget);

      await tester.tap(find.text('Current location'));
      await tester.pumpAndSettle();
      expect(_title('Cairo, EG'), findsOneWidget);
      expect(settings.selected, isNull);
    });

    testWidgets('the chosen city is remembered on the next launch', (tester) async {
      final store = MemoryStore();
      final first = AppSettings(store: store)
        ..addPlace(_alexandria)
        ..select(_alexandria);
      await tester.pump(); // let the saves finish
      expect(first.selected, _alexandria);

      final location = FakeLocationProvider();
      final api = FakeOpenMeteo();
      await _pumpApp(
        tester,
        service: api.service,
        location: location,
        settings: await AppSettings.load(store),
      );

      expect(_title('Alexandria, EG'), findsOneWidget);
      expect(location.calls, 0); // no need for the device location
    });

    testWidgets('remove a saved city, then undo', (tester) async {
      final store = MemoryStore();
      final cache = WeatherCache(store);
      final settings = AppSettings(store: store, places: [_alexandria])
        ..select(_alexandria);
      await _pumpApp(
        tester,
        service: FakeOpenMeteo().service,
        settings: settings,
        cache: cache,
      );
      expect(_title('Alexandria, EG'), findsOneWidget);

      await tester.tap(_title('Alexandria, EG'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove Alexandria'));
      await tester.pumpAndSettle();

      // Removed: the screen falls back to the current location.
      expect(settings.places, isEmpty);
      expect(settings.selected, isNull);
      expect(find.text('Alexandria removed'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(settings.places, [_alexandria]);
      expect(settings.selected, _alexandria);
      expect(find.text('Alexandria removed'), findsNothing);

      // Remove again and close the sheet: the cached weather goes too.
      await tester.tap(find.byTooltip('Remove Alexandria'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 40));
      await tester.pumpAndSettle();
      expect(settings.places, isEmpty);
      expect(await cache.load(_alexandria), isNull);
      expect(_title('Cairo, EG'), findsOneWidget);
    });

    testWidgets('search explains no matches and failures', (tester) async {
      await _pumpApp(
        tester,
        geocoding: _fakeGeocoding(body: {'generationtime_ms': 0.1}),
      );
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      await _search(tester, 'Xyzzyq');
      expect(find.text('No cities found.'), findsOneWidget);

      // Clearing the box goes back to the prompt.
      await tester.tap(find.byTooltip('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('Type at least 2 letters of a city name.'), findsOneWidget);
    });

    testWidgets('search without a connection', (tester) async {
      await _pumpApp(tester, geocoding: _fakeGeocoding(offline: true));
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      await _search(tester, 'Cairo');
      expect(find.text('Search failed. Check your internet connection.'), findsOneWidget);
    });

    testWidgets('location error offers city search', (tester) async {
      await _pumpApp(
        tester,
        location: FakeLocationProvider(
          error: const LocationException(LocationIssue.serviceDisabled, 'off'),
        ),
      );
      await tester.tap(find.text('Search for a city'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
    });
  });

  group('Arabic', () {
    testWidgets('lays out right-to-left with Arabic text', (tester) async {
      final api = FakeOpenMeteo();
      await _pumpApp(
        tester,
        service: api.service,
        settings: AppSettings(store: MemoryStore(), languageCode: 'ar'),
      );

      final home = tester.element(find.byType(HomeScreen));
      expect(Directionality.of(home), TextDirection.rtl);
      expect(Localizations.localeOf(home), const Locale('ar'));

      expect(_inside(CurrentWeatherView, find.text('غائم جزئياً')), findsOneWidget);
      expect(_inside(WeatherDetailsRow, find.text('الإحساس الحراري')), findsOneWidget);
      expect(_inside(WeatherDetailsRow, find.text('13 كم/س')), findsOneWidget);
      expect(_inside(WeatherDetailsRow, find.text('شمالية غربية')), findsOneWidget);
      expect(_inside(HourlyForecastStrip, find.text('الآن')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('توقعات 3 أيام')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('غداً')), findsOneWidget);
      expect(_inside(ForecastCard, find.text('مطر خفيف')), findsOneWidget);
      expect(find.textContaining('البيانات من Open-Meteo.com'), findsOneWidget);

      // Numbers stay left-to-right so "21°" doesn't become "°21".
      final temperature = tester.widget<Text>(_inside(CurrentWeatherView, find.text('21°')));
      expect(temperature.textDirection, TextDirection.ltr);

      // Hours and dates use Western digits like the rest of the screen, even
      // though Flutter's Arabic date data uses Arabic-Indic ones.
      // (intl puts a narrow no-break space, U+202F, between hour and "م".)
      expect(_inside(HourlyForecastStrip, find.text('1 م')), findsOneWidget);
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
      expect(texts.where(RegExp('[٠-٩]').hasMatch), isEmpty);

      // The place name is requested in Arabic too.
      expect(api.placeNameRequests.single.queryParameters['localityLanguage'], 'ar');
    });

    testWidgets('follows an Arabic device language', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('ar', 'EG')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await _pumpApp(tester, service: FakeOpenMeteo().service);

      expect(Directionality.of(tester.element(find.byType(HomeScreen))), TextDirection.rtl);
      expect(find.text('غداً'), findsOneWidget);
    });

    testWidgets('switching language in settings reloads names in that language', (tester) async {
      final api = FakeOpenMeteo();
      final settings = await _pumpApp(tester, service: api.service);
      expect(_inside(CurrentWeatherView, find.text('Partly cloudy')), findsOneWidget);

      await _chooseSetting(tester, 'العربية');

      expect(settings.languageCode, 'ar');
      expect(Directionality.of(tester.element(find.byType(HomeScreen))), TextDirection.rtl);
      expect(_inside(CurrentWeatherView, find.text('غائم جزئياً')), findsOneWidget);
      expect(
        api.placeNameRequests.map((u) => u.queryParameters['localityLanguage']),
        ['en', 'ar'],
      );

      // And back to English.
      await _chooseSetting(tester, 'English');
      expect(Directionality.of(tester.element(find.byType(HomeScreen))), TextDirection.ltr);
      expect(_inside(CurrentWeatherView, find.text('Partly cloudy')), findsOneWidget);
    });

    testWidgets('search and error screens are translated', (tester) async {
      await _pumpApp(
        tester,
        settings: AppSettings(store: MemoryStore(), languageCode: 'ar'),
        location: FakeLocationProvider(
          error: const LocationException(LocationIssue.permissionDenied, 'denied'),
        ),
      );
      expect(find.text('مطلوب تحديد الموقع'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      await tester.tap(find.text('البحث عن مدينة'));
      await tester.pumpAndSettle();
      expect(find.text('يرجى كتابة حرفين على الأقل من اسم المدينة.'), findsOneWidget);
    });
  });
}

/// A location lookup that never completes.
class _NeverLocation implements LocationProvider {
  @override
  Future<Coordinates> currentLocation() => Completer<Coordinates>().future;

  @override
  Future<bool> openSettingsFor(LocationIssue issue) async => false;
}
