import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_checker_app/services/open_weather_service.dart';
import 'package:weather_checker_app/services/weather_service.dart';

import 'fixtures.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

OpenWeatherService _api(MockClientHandler handler, {String apiKey = 'test-key'}) =>
    OpenWeatherService(
      apiKey: apiKey,
      client: MockClient(handler),
      clock: () => fixtureNow,
      timeout: const Duration(milliseconds: 50),
    );

Matcher _throwsKind(WeatherErrorKind kind) => throwsA(
      isA<WeatherApiException>().having((e) => e.kind, 'kind', kind),
    );

void main() {
  test('fetchReport calls both endpoints with metric units', () async {
    final requests = <Uri>[];
    final api = _api((request) async {
      requests.add(request.url);
      return request.url.path.endsWith('/weather')
          ? _json(currentWeatherJson())
          : _json(forecastJson());
    });

    final report = await api.fetchReport(latitude: 51.50722, longitude: -0.12758);

    expect(report.current.locationName, 'London, GB');
    expect(report.forecast, hasLength(3));
    expect(report.hourly, hasLength(8));
    expect(report.hourly.first.time, DateTime.utc(2026, 12, 15, 12));
    expect(report.fetchedAt, fixtureNow);
    expect(report.localToday, DateTime.utc(2026, 12, 15));

    expect(requests.map((u) => u.path).toSet(), {
      '/data/2.5/weather',
      '/data/2.5/forecast',
    });
    for (final uri in requests) {
      expect(uri.host, 'api.openweathermap.org');
      expect(uri.scheme, 'https');
      expect(uri.queryParameters, {
        'lat': '51.5072',
        'lon': '-0.1276',
        'units': 'metric',
        'appid': 'test-key',
      });
    }
  });

  test('a saved place name replaces the one from OpenWeather', () async {
    final api = _api((request) async => request.url.path.endsWith('/weather')
        ? _json(currentWeatherJson())
        : _json(forecastJson()));

    final report = await api.fetchReport(
      latitude: 51.5,
      longitude: -0.13,
      placeName: 'Westminster, GB',
    );

    expect(report.current.locationName, 'Westminster, GB');
    expect(report.current.temperature, 8.3);
    expect(api.attribution, 'OpenWeather');
  });

  test('does not make a request without an API key', () async {
    var called = false;
    final api = _api((_) async {
      called = true;
      return _json({});
    }, apiKey: '  ');

    expect(api.hasApiKey, isFalse);
    await expectLater(
      api.fetchReport(latitude: 0, longitude: 0),
      _throwsKind(WeatherErrorKind.missingApiKey),
    );
    expect(called, isFalse);
  });

  test('maps HTTP errors to friendly error kinds', () async {
    for (final (status, kind) in [
      (401, WeatherErrorKind.invalidApiKey),
      (429, WeatherErrorKind.rateLimited),
      (500, WeatherErrorKind.server),
    ]) {
      final api = _api((_) async => _json({'cod': status, 'message': 'x'}, status));
      await expectLater(
        api.fetchCurrent(latitude: 0, longitude: 0),
        _throwsKind(kind),
        reason: 'HTTP $status',
      );
    }
  });

  test('reports network failures', () async {
    final api = _api((_) async => throw http.ClientException('offline'));
    await expectLater(
      api.fetchCurrent(latitude: 0, longitude: 0),
      _throwsKind(WeatherErrorKind.network),
    );
  });

  test('reports timeouts', () async {
    final api = _api((_) => Completer<http.Response>().future);
    await expectLater(
      api.fetchCurrent(latitude: 0, longitude: 0),
      _throwsKind(WeatherErrorKind.timeout),
    );
  });

  test('reports malformed or unexpected responses', () async {
    final notJson = _api((_) async => http.Response('<html>oops</html>', 200));
    await expectLater(
      notJson.fetchCurrent(latitude: 0, longitude: 0),
      _throwsKind(WeatherErrorKind.badResponse),
    );

    final wrongShape = _api((_) async => _json({'main': 'nope'}));
    await expectLater(
      wrongShape.fetchCurrent(latitude: 0, longitude: 0),
      _throwsKind(WeatherErrorKind.badResponse),
    );
  });
}
