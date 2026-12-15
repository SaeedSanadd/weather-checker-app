import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_checker_app/services/geocoding_service.dart';
import 'package:weather_checker_app/services/weather_service.dart';

import 'fixtures.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  test('searches Open-Meteo geocoding in the app language', () async {
    final requests = <Uri>[];
    final service = GeocodingService(
      client: MockClient((request) async {
        requests.add(request.url);
        return _json(geocodingJson());
      }),
    );

    final places = await service.search('  Alexandria ', languageCode: 'ar');

    expect(places.map((p) => p.label), ['Alexandria, EG', 'Alexandria, US']);
    final uri = requests.single;
    expect(uri.scheme, 'https');
    expect(uri.host, 'geocoding-api.open-meteo.com');
    expect(uri.path, '/v1/search');
    expect(uri.queryParameters, {
      'name': 'Alexandria',
      'count': '10',
      'language': 'ar',
      'format': 'json',
    });
  });

  test('no results key means no matches', () async {
    final service = GeocodingService(
      client: MockClient((_) async => _json({'generationtime_ms': 0.2})),
    );
    expect(await service.search('Xyzzyq'), isEmpty);
  });

  test('does not search for fewer than 2 characters', () async {
    var called = false;
    final service = GeocodingService(
      client: MockClient((_) async {
        called = true;
        return _json(geocodingJson());
      }),
    );

    expect(await service.search(''), isEmpty);
    expect(await service.search(' a '), isEmpty);
    expect(called, isFalse);
  });

  test('reports failures like the weather services do', () async {
    final offline = GeocodingService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    await expectLater(
      offline.search('Cairo'),
      throwsA(isA<WeatherApiException>()
          .having((e) => e.kind, 'kind', WeatherErrorKind.network)),
    );

    final garbled = GeocodingService(
      client: MockClient((_) async => _json({'results': 'nope'})),
    );
    await expectLater(
      garbled.search('Cairo'),
      throwsA(isA<WeatherApiException>()
          .having((e) => e.kind, 'kind', WeatherErrorKind.badResponse)),
    );
  });
}
