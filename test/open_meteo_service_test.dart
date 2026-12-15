import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_checker_app/models/weather_condition.dart';
import 'package:weather_checker_app/services/open_meteo_service.dart';
import 'package:weather_checker_app/services/weather_service.dart';

import 'fixtures.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

bool _isGeocoder(http.Request r) => r.url.host == 'api.bigdatacloud.net';

OpenMeteoService _service(MockClientHandler handler) => OpenMeteoService(
      client: MockClient(handler),
      clock: () => fixtureNow,
      timeout: const Duration(milliseconds: 200),
      placeNameTimeout: const Duration(milliseconds: 200),
    );

void main() {
  test('fetchReport requests the forecast and the place name', () async {
    final requests = <Uri>[];
    final service = _service((request) async {
      requests.add(request.url);
      return _isGeocoder(request) ? _json(bigDataCloudJson()) : _json(openMeteoJson());
    });

    final report = await service.fetchReport(latitude: 30.04442, longitude: 31.23571);

    expect(report.current.locationName, 'Cairo, EG');
    expect(report.current.temperature, 21.4);
    expect(report.current.condition.type, ConditionType.partlyCloudy);
    expect(report.forecast, hasLength(3));
    expect(report.forecast.first.condition.type, ConditionType.lightRain);
    expect(report.hourly, hasLength(24));
    expect(report.hourly.first.time, DateTime.utc(2026, 12, 15, 12));
    expect(report.fetchedAt, fixtureNow);
    expect(report.localToday, DateTime.utc(2026, 12, 15));
    expect(service.attribution, 'Open-Meteo.com');

    final forecast = requests.singleWhere((u) => u.host == 'api.open-meteo.com');
    expect(forecast.scheme, 'https');
    expect(forecast.path, '/v1/forecast');
    expect(forecast.queryParameters, allOf(
      containsPair('latitude', '30.0444'),
      containsPair('longitude', '31.2357'),
      containsPair('wind_speed_unit', 'ms'),
      containsPair('timezone', 'auto'),
      containsPair('forecast_days', '4'),
    ));
    expect(forecast.queryParameters['current'], contains('weather_code'));
    expect(forecast.queryParameters['daily'], contains('temperature_2m_max'));
    expect(forecast.queryParameters['hourly'], contains('precipitation_probability'));
    expect(forecast.queryParameters.containsKey('appid'), isFalse); // no key

    final geocode = requests.singleWhere((u) => u.host == 'api.bigdatacloud.net');
    expect(geocode.path, '/data/reverse-geocode-client');
    expect(geocode.queryParameters['latitude'], '30.0444');
    expect(geocode.queryParameters['localityLanguage'], 'en');
  });

  test('asks for the place name in the app language', () async {
    final requests = <Uri>[];
    final service = _service((request) async {
      requests.add(request.url);
      return _isGeocoder(request)
          ? _json({...bigDataCloudJson(), 'city': 'القاهرة'})
          : _json(openMeteoJson());
    });

    final report = await service.fetchReport(
      latitude: 30.04,
      longitude: 31.24,
      languageCode: 'ar',
    );

    expect(report.current.locationName, 'القاهرة, EG');
    final geocode = requests.singleWhere((u) => u.host == 'api.bigdatacloud.net');
    expect(geocode.queryParameters['localityLanguage'], 'ar');
  });

  test('uses a given place name without a reverse-geocoding request', () async {
    final hosts = <String>[];
    final service = _service((request) async {
      hosts.add(request.url.host);
      return _json(openMeteoJson());
    });

    final report = await service.fetchReport(
      latitude: 31.2,
      longitude: 29.9,
      placeName: 'Alexandria, EG',
    );

    expect(report.current.locationName, 'Alexandria, EG');
    expect(hosts, ['api.open-meteo.com']);
  });

  test('still shows the weather when the place-name lookup fails', () async {
    for (final failure in <Future<http.Response> Function()>[
      () async => _json({'error': 'nope'}, 500),
      () async => throw http.ClientException('offline'),
      () async => http.Response('not json', 200),
    ]) {
      final service = _service((request) =>
          _isGeocoder(request) ? failure() : Future.value(_json(openMeteoJson())));
      final report = await service.fetchReport(latitude: 0, longitude: 0);
      expect(report.current.locationName, isEmpty);
      expect(report.forecast, hasLength(3));
    }
  });

  test('reports forecast errors', () async {
    final down = _service((request) async =>
        _isGeocoder(request) ? _json(bigDataCloudJson()) : _json({'error': true}, 500));
    await expectLater(
      down.fetchReport(latitude: 0, longitude: 0),
      throwsA(isA<WeatherApiException>()
          .having((e) => e.kind, 'kind', WeatherErrorKind.server)),
    );

    final wrongShape = _service((request) async =>
        _isGeocoder(request) ? _json(bigDataCloudJson()) : _json({'current': 'nope'}));
    await expectLater(
      wrongShape.fetchReport(latitude: 0, longitude: 0),
      throwsA(isA<WeatherApiException>()
          .having((e) => e.kind, 'kind', WeatherErrorKind.badResponse)),
    );
  });

  group('placeNameFromBigDataCloud', () {
    test('prefers city, then locality, then region', () {
      expect(placeNameFromBigDataCloud(bigDataCloudJson()), 'Cairo, EG');
      expect(
        placeNameFromBigDataCloud({...bigDataCloudJson(), 'city': ''}),
        'Downtown, EG',
      );
      expect(
        placeNameFromBigDataCloud({
          ...bigDataCloudJson(),
          'city': '',
          'locality': '',
        }),
        'Cairo Governorate, EG',
      );
      expect(placeNameFromBigDataCloud({'countryCode': 'EG'}), 'EG');
      expect(placeNameFromBigDataCloud({}), '');
    });
  });
}
