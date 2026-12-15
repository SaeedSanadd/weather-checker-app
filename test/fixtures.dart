/// Canned OpenWeather, Open-Meteo and BigDataCloud responses shaped like the
/// real APIs.
library;

import 'dart:convert';

/// Round-trips through JSON so collections have the same runtime types
/// (`Map<String, dynamic>`, `List<dynamic>`) as a real decoded response.
Map<String, dynamic> _asDecodedJson(Map<String, dynamic> value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

/// "Now" for every test: Tuesday 15 Dec 2026, 10:00 UTC.
final fixtureNow = DateTime.utc(2026, 12, 15, 10);

int _unix(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

/// `/data/2.5/weather` response: 8.3 °C, broken clouds, 72 % humidity,
/// 4.1 m/s wind from 230° (SW).
Map<String, dynamic> currentWeatherJson({
  String name = 'London',
  String icon = '04d',
  int timezone = 0,
}) =>
    {
      'coord': {'lon': -0.1276, 'lat': 51.5072},
      'weather': [
        {'id': 803, 'main': 'Clouds', 'description': 'broken clouds', 'icon': icon},
      ],
      'base': 'stations',
      'main': {
        'temp': 8.3,
        'feels_like': 6.1,
        'temp_min': 7.2,
        'temp_max': 9.4,
        'pressure': 1012,
        'humidity': 72,
      },
      'visibility': 10000,
      'wind': {'speed': 4.1, 'deg': 230, 'gust': 7.2},
      'clouds': {'all': 75},
      'dt': _unix(fixtureNow),
      'sys': {'country': 'GB', 'sunrise': 1797321600, 'sunset': 1797350400},
      'timezone': timezone,
      'id': 2643743,
      'name': name,
      'cod': 200,
    };

Map<String, dynamic> _condition(int id, String main, String description, String icon) =>
    {'id': id, 'main': main, 'description': description, 'icon': icon};

/// `/data/2.5/forecast` response: 40 three-hourly slots starting
/// 15 Dec 2026 12:00 UTC.
///
/// Slot k has temp k °C (min k-1, max k+1), humidity 70 %, wind 2 + (k % 4)
/// m/s and clear sky, except:
///   k=6  (16 Dec 06:00 UTC) snow
///   k=8  (16 Dec 12:00 UTC) light rain
///   k=9  (16 Dec 15:00 UTC) 65 % chance of precipitation
///   k=10 (16 Dec 18:00 UTC) few clouds
///   k=16 (17 Dec 12:00 UTC) scattered clouds
Map<String, dynamic> forecastJson({int timezone = 0}) {
  final start = DateTime.utc(2026, 12, 15, 12);
  final special = {
    6: _condition(600, 'Snow', 'light snow', '13d'),
    8: _condition(500, 'Rain', 'light rain', '10d'),
    10: _condition(801, 'Clouds', 'few clouds', '02d'),
    16: _condition(802, 'Clouds', 'scattered clouds', '03d'),
  };

  return {
    'cod': '200',
    'message': 0,
    'cnt': 40,
    'list': [
      for (var k = 0; k < 40; k++)
        {
          'dt': _unix(start.add(Duration(hours: 3 * k))),
          'main': {
            'temp': k.toDouble(),
            'feels_like': k - 2.0,
            'temp_min': k - 1.0,
            'temp_max': k + 1.0,
            'pressure': 1015,
            'humidity': 70,
          },
          'weather': [special[k] ?? _condition(800, 'Clear', 'clear sky', '01n')],
          'clouds': {'all': 20},
          'wind': {'speed': 2.0 + (k % 4), 'deg': 180, 'gust': 4.0},
          'visibility': 10000,
          'pop': k == 9 ? 0.65 : 0,
          'sys': {'pod': 'd'},
          'dt_txt': start.add(Duration(hours: 3 * k)).toIso8601String(),
        },
    ],
    'city': {
      'id': 2643743,
      'name': 'London',
      'coord': {'lat': 51.5072, 'lon': -0.1276},
      'country': 'GB',
      'timezone': timezone,
    },
  };
}

/// Open-Meteo `/v1/forecast` response for a place at UTC+2, fetched at
/// [fixtureNow] (12:00 local). Current: 21.4 °C, partly cloudy, feels 19.4,
/// 48 % humidity, 3.6 m/s wind from 315° (NW).
///
/// Hourly: 48 hours from 15 Dec 00:00 local. Hour i is (10 + i) °C, so each
/// hour is easy to tell apart (12:00 → 22°, 13:00 → 23°, ...). Clear sky,
/// except 14:00 on 15 Dec: light rain with a 70 % chance. Night is
/// 18:00–05:59.
///
/// Daily (today first):  15 Dec partly cloudy  13.0–22.1
///                       16 Dec light rain     12.4–19.6  80 %
///                       17 Dec clear sky       9.8–23.4   0 %
///                       18 Dec thunderstorm   10.5–18.2  55 %
Map<String, dynamic> openMeteoJson() => _asDecodedJson({
      'latitude': 30.05,
      'longitude': 31.25,
      'generationtime_ms': 0.5,
      'utc_offset_seconds': 7200,
      'timezone': 'Africa/Cairo',
      'timezone_abbreviation': 'GMT+2',
      'elevation': 23.0,
      'current_units': {'time': 'iso8601', 'temperature_2m': '°C'},
      'current': {
        'time': '2026-12-15T12:00',
        'interval': 900,
        'temperature_2m': 21.4,
        'relative_humidity_2m': 48,
        'apparent_temperature': 19.4,
        'is_day': 1,
        'weather_code': 2,
        'wind_speed_10m': 3.6,
        'wind_direction_10m': 315,
      },
      'hourly_units': {'time': 'iso8601', 'temperature_2m': '°C'},
      'hourly': {
        'time': [
          for (var i = 0; i < 48; i++)
            DateTime.utc(2026, 12, 15, i).toIso8601String().substring(0, 16),
        ],
        'temperature_2m': [for (var i = 0; i < 48; i++) 10.0 + i],
        'weather_code': [for (var i = 0; i < 48; i++) i == 14 ? 61 : 0],
        'precipitation_probability': [for (var i = 0; i < 48; i++) i == 14 ? 70 : 0],
        'is_day': [for (var i = 0; i < 48; i++) (i % 24 >= 6 && i % 24 < 18) ? 1 : 0],
      },
      'daily_units': {'time': 'iso8601', 'temperature_2m_max': '°C'},
      'daily': {
        'time': ['2026-12-15', '2026-12-16', '2026-12-17', '2026-12-18'],
        'weather_code': [2, 61, 0, 95],
        'temperature_2m_max': [22.1, 19.6, 23.4, 18.2],
        'temperature_2m_min': [13.0, 12.4, 9.8, 10.5],
        'precipitation_probability_max': [10, 80, 0, 55],
        'wind_speed_10m_max': [5.2, 7.9, 4.1, 9.3],
        'relative_humidity_2m_mean': [50, 70, 45, 65],
      },
    });

/// Open-Meteo geocoding `/v1/search?name=Alexandria` response.
Map<String, dynamic> geocodingJson() => _asDecodedJson({
      'results': [
        {
          'id': 361058,
          'name': 'Alexandria',
          'latitude': 31.20176,
          'longitude': 29.91582,
          'elevation': 32.0,
          'feature_code': 'PPLA',
          'country_code': 'EG',
          'timezone': 'Africa/Cairo',
          'population': 3811516,
          'country': 'Egypt',
          'admin1': 'Alexandria',
        },
        {
          'id': 4744709,
          'name': 'Alexandria',
          'latitude': 38.80484,
          'longitude': -77.04692,
          'elevation': 13.0,
          'feature_code': 'PPLA2',
          'country_code': 'US',
          'timezone': 'America/New_York',
          'population': 159467,
          'country': 'United States',
          'admin1': 'Virginia',
        },
      ],
      'generationtime_ms': 0.7,
    });

/// BigDataCloud `/data/reverse-geocode-client` response.
Map<String, dynamic> bigDataCloudJson() => {
      'latitude': 30.05,
      'longitude': 31.25,
      'lookupSource': 'coordinates',
      'localityLanguageRequested': 'en',
      'continent': 'Africa',
      'countryName': 'Egypt',
      'countryCode': 'EG',
      'principalSubdivision': 'Cairo Governorate',
      'city': 'Cairo',
      'locality': 'Downtown',
      'postcode': '',
    };
