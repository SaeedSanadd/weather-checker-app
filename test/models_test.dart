import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_checker_app/models/current_weather.dart';
import 'package:weather_checker_app/models/daily_forecast.dart';
import 'package:weather_checker_app/models/hourly_forecast.dart';
import 'package:weather_checker_app/models/place.dart';
import 'package:weather_checker_app/models/weather_condition.dart';
import 'package:weather_checker_app/models/weather_report.dart';

import 'fixtures.dart';

/// Encodes and decodes [value], as the cache does.
Map<String, dynamic> _roundTrip(Map<String, dynamic> value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

void main() {
  group('CurrentWeather.fromOpenWeather', () {
    test('parses an OpenWeather response', () {
      final w = CurrentWeather.fromOpenWeather(currentWeatherJson());

      expect(w.locationName, 'London, GB');
      expect(w.temperature, 8.3);
      expect(w.feelsLike, 6.1);
      expect(w.humidity, 72);
      expect(w.windSpeed, 4.1);
      expect(w.windDirection, 230);
      expect(w.condition.type, ConditionType.mostlyCloudy); // 803
      expect(w.condition.group, ConditionGroup.clouds);
      expect(w.condition.isNight, isFalse);
      expect(w.observedAt, fixtureNow);
    });

    test('detects night from the icon code', () {
      final w = CurrentWeather.fromOpenWeather(currentWeatherJson(icon: '04n'));
      expect(w.condition.isNight, isTrue);
    });

    test('tolerates a missing place name and wind direction', () {
      final json = currentWeatherJson(name: '');
      (json['wind'] as Map).remove('deg');
      final w = CurrentWeather.fromOpenWeather(json);
      expect(w.locationName, 'GB');
      expect(w.windDirection, isNull);
    });
  });

  group('CurrentWeather.fromOpenMeteo', () {
    test('parses an Open-Meteo response', () {
      final w = CurrentWeather.fromOpenMeteo(
        openMeteoJson(),
        locationName: 'Cairo, EG',
      );

      expect(w.locationName, 'Cairo, EG');
      expect(w.temperature, 21.4);
      expect(w.feelsLike, 19.4);
      expect(w.humidity, 48);
      expect(w.windSpeed, 3.6);
      expect(w.windDirection, 315);
      expect(w.condition, const WeatherCondition(ConditionType.partlyCloudy));
      expect(w.utcOffset, const Duration(hours: 2));
      expect(w.observedAt, fixtureNow); // 12:00 at UTC+2
    });

    test('reads night from is_day', () {
      final json = openMeteoJson();
      (json['current'] as Map)['is_day'] = 0;
      expect(CurrentWeather.fromOpenMeteo(json).condition.isNight, isTrue);
    });

    test('copyWith replaces only the name', () {
      final w = CurrentWeather.fromOpenMeteo(openMeteoJson()).copyWith(
        locationName: 'Giza, EG',
      );
      expect(w.locationName, 'Giza, EG');
      expect(w.temperature, 21.4);
    });
  });

  group('ConditionType', () {
    test('maps OpenWeather ids', () {
      const expected = {
        211: ConditionType.thunderstorm,
        300: ConditionType.lightDrizzle,
        310: ConditionType.drizzle,
        500: ConditionType.lightRain,
        502: ConditionType.heavyRain,
        511: ConditionType.freezingRain,
        521: ConditionType.showers,
        601: ConditionType.snow,
        613: ConditionType.sleet,
        621: ConditionType.snowShowers,
        701: ConditionType.mist,
        721: ConditionType.haze,
        741: ConditionType.fog,
        761: ConditionType.dust,
        781: ConditionType.tornado,
        800: ConditionType.clearSky,
        801: ConditionType.mainlyClear,
        802: ConditionType.partlyCloudy,
        803: ConditionType.mostlyCloudy,
        804: ConditionType.overcast,
        0: ConditionType.unknown,
      };
      expected.forEach((code, type) {
        expect(ConditionType.fromOpenWeatherCode(code), type, reason: 'id $code');
      });
    });

    test('maps WMO codes', () {
      const expected = {
        0: ConditionType.clearSky,
        1: ConditionType.mainlyClear,
        2: ConditionType.partlyCloudy,
        3: ConditionType.overcast,
        45: ConditionType.fog,
        48: ConditionType.rimeFog,
        53: ConditionType.drizzle,
        57: ConditionType.freezingDrizzle,
        61: ConditionType.lightRain,
        63: ConditionType.rain,
        67: ConditionType.freezingRain,
        75: ConditionType.heavySnow,
        81: ConditionType.showers,
        86: ConditionType.snowShowers,
        95: ConditionType.thunderstorm,
        99: ConditionType.thunderstormWithHail,
        1234: ConditionType.unknown,
      };
      expected.forEach((code, type) {
        expect(ConditionType.fromWmoCode(code), type, reason: 'code $code');
      });
    });

    test('every type belongs to the expected group', () {
      expect(ConditionType.sleet.group, ConditionGroup.snow);
      expect(ConditionType.showers.group, ConditionGroup.rain);
      expect(ConditionType.mist.group, ConditionGroup.atmosphere);
      expect(ConditionType.mainlyClear.group, ConditionGroup.clear);
      expect(ConditionType.unknown.group, ConditionGroup.unknown);
    });
  });

  group('WeatherCondition', () {
    test('passes night through from WMO codes', () {
      expect(WeatherCondition.fromWmoCode(0, isNight: true).isNight, isTrue);
      expect(WeatherCondition.fromWmoCode(0).isNight, isFalse);
    });

    test('treats a missing OpenWeather weather array as unknown', () {
      expect(WeatherCondition.fromOpenWeather(null), WeatherCondition.unknown);
      expect(WeatherCondition.fromOpenWeather(const []), WeatherCondition.unknown);
    });

    test('round-trips through JSON; unknown names become unknown', () {
      const night = WeatherCondition(ConditionType.lightSnow, isNight: true);
      expect(WeatherCondition.fromJson(_roundTrip(night.toJson())), night);
      expect(
        WeatherCondition.fromJson({'type': 'volcano', 'night': false}),
        WeatherCondition.unknown,
      );
    });

    test('asDaytime drops night', () {
      const night = WeatherCondition(ConditionType.clearSky, isNight: true);
      expect(night.asDaytime(), const WeatherCondition(ConditionType.clearSky));
    });
  });

  group('DailyForecast.listFromOpenWeather', () {
    test('summarises the next three days, skipping today', () {
      final days = DailyForecast.listFromOpenWeather(
        forecastJson(),
        now: fixtureNow,
      );

      expect(days.map((d) => d.date), [
        DateTime.utc(2026, 12, 16),
        DateTime.utc(2026, 12, 17),
        DateTime.utc(2026, 12, 18),
      ]);

      // 16 Dec UTC = slots 4..11.
      final first = days.first;
      expect(first.tempMin, 3);
      expect(first.tempMax, 12);
      expect(first.condition.type, ConditionType.lightRain); // the noon slot
      expect(first.condition.isNight, isFalse);
      expect(first.precipitationChance, 0.65);
      expect(first.windSpeed, 5);
      expect(first.humidity, 70);

      expect(days[1].tempMin, 11);
      expect(days[1].tempMax, 20);
      expect(days[1].condition.type, ConditionType.partlyCloudy); // 802

      expect(days[2].tempMin, 19);
      expect(days[2].tempMax, 28);
      expect(days[2].condition.type, ConditionType.clearSky);
      expect(days[2].condition.isNight, isFalse); // icon was 01n
      expect(days[2].precipitationChance, 0);
    });

    test("groups by the location's local day, not UTC", () {
      // UTC-5: local 16 Dec runs 05:00 UTC 16 Dec to 05:00 UTC 17 Dec,
      // i.e. slots 6..13. Local noon (17:00 UTC) is nearest slot 10.
      final days = DailyForecast.listFromOpenWeather(
        forecastJson(timezone: -5 * 3600),
        now: fixtureNow,
      );

      expect(days.first.date, DateTime.utc(2026, 12, 16));
      expect(days.first.tempMin, 5);
      expect(days.first.tempMax, 14);
      expect(days.first.condition.type, ConditionType.mainlyClear); // 801
    });

    test('returns fewer days when the data runs out', () {
      final json = forecastJson();
      json['list'] = (json['list'] as List).take(8).toList(); // up to 16 Dec 09:00
      final days = DailyForecast.listFromOpenWeather(json, now: fixtureNow);
      expect(days, hasLength(1));
    });
  });

  group('DailyForecast.listFromOpenMeteo', () {
    test('returns the three days after today', () {
      final days = DailyForecast.listFromOpenMeteo(openMeteoJson());

      expect(days.map((d) => d.date), [
        DateTime.utc(2026, 12, 16),
        DateTime.utc(2026, 12, 17),
        DateTime.utc(2026, 12, 18),
      ]);

      final first = days.first;
      expect(first.tempMin, 12.4);
      expect(first.tempMax, 19.6);
      expect(first.condition.type, ConditionType.lightRain);
      expect(first.precipitationChance, 0.8);
      expect(first.windSpeed, 7.9);
      expect(first.humidity, 70);

      expect(days[1].condition.type, ConditionType.clearSky);
      expect(days[1].precipitationChance, 0);
      expect(days[2].condition.type, ConditionType.thunderstorm);
    });

    test('respects the requested number of days', () {
      expect(DailyForecast.listFromOpenMeteo(openMeteoJson(), days: 2), hasLength(2));
    });

    test('skips days with missing temperatures and tolerates missing extras', () {
      final json = openMeteoJson();
      final daily = json['daily'] as Map<String, dynamic>;
      (daily['temperature_2m_max'] as List)[2] = null; // 17 Dec
      daily.remove('relative_humidity_2m_mean');
      daily.remove('precipitation_probability_max');

      final days = DailyForecast.listFromOpenMeteo(json);
      expect(days.map((d) => d.date), [
        DateTime.utc(2026, 12, 16),
        DateTime.utc(2026, 12, 18),
      ]);
      expect(days.first.humidity, 0);
      expect(days.first.precipitationChance, 0);
    });
  });

  group('HourlyForecast.listFromOpenMeteo', () {
    test('returns 24 hours starting with the current hour', () {
      final hours = HourlyForecast.listFromOpenMeteo(openMeteoJson());

      expect(hours, hasLength(24));
      expect(hours.first.time, DateTime.utc(2026, 12, 15, 12));
      expect(hours.first.temperature, 22);
      expect(hours.last.time, DateTime.utc(2026, 12, 16, 11));
      expect(hours.last.temperature, 45);

      final rainy = hours[2]; // 14:00
      expect(rainy.condition.type, ConditionType.lightRain);
      expect(rainy.precipitationChance, 0.7);
      expect(hours[1].precipitationChance, 0);

      expect(hours[5].condition.isNight, isFalse); // 17:00
      expect(hours[6].condition.isNight, isTrue); // 18:00
      expect(hours[18].condition.isNight, isFalse); // 06:00 next day
    });

    test('starts at the top of the current hour', () {
      final json = openMeteoJson();
      (json['current'] as Map)['time'] = '2026-12-15T12:45';
      final hours = HourlyForecast.listFromOpenMeteo(json, hours: 3);
      expect(hours.map((h) => h.time.hour), [12, 13, 14]);
    });

    test('skips hours without a temperature; no hourly block means none', () {
      final json = openMeteoJson();
      ((json['hourly'] as Map)['temperature_2m'] as List)[13] = null;
      final hours = HourlyForecast.listFromOpenMeteo(json, hours: 3);
      expect(hours.map((h) => h.time.hour), [12, 14, 15]);

      json.remove('hourly');
      expect(HourlyForecast.listFromOpenMeteo(json), isEmpty);
    });
  });

  group('HourlyForecast.listFromOpenWeather', () {
    test('takes the 3-hourly slots covering the next 24 hours', () {
      final hours = HourlyForecast.listFromOpenWeather(forecastJson());

      expect(hours, hasLength(8));
      expect(hours.first.time, DateTime.utc(2026, 12, 15, 12));
      expect(hours[1].time, DateTime.utc(2026, 12, 15, 15));
      expect(hours.map((h) => h.temperature), [0, 1, 2, 3, 4, 5, 6, 7]);
      expect(hours[6].condition.type, ConditionType.lightSnow);
      expect(hours[6].condition.isNight, isFalse); // icon 13d
      expect(hours[0].condition.isNight, isTrue); // icon 01n
    });

    test("shows times in the location's time zone", () {
      final hours = HourlyForecast.listFromOpenWeather(
        forecastJson(timezone: 3 * 3600),
        hours: 6,
      );
      expect(hours.map((h) => h.time), [
        DateTime.utc(2026, 12, 15, 15),
        DateTime.utc(2026, 12, 15, 18),
      ]);
    });
  });

  group('Place', () {
    test('parses an Open-Meteo geocoding result', () {
      final results = geocodingJson()['results'] as List;
      final alex = Place.fromOpenMeteoGeocoding(results[0] as Map<String, dynamic>);
      final virginia = Place.fromOpenMeteoGeocoding(results[1] as Map<String, dynamic>);

      expect(alex.id, 361058);
      expect(alex.latitude, 31.20176);
      expect(alex.longitude, 29.91582);
      expect(alex.label, 'Alexandria, EG');
      expect(alex.detail, 'Egypt'); // region repeats the name, so it is skipped
      expect(virginia.detail, 'Virginia, United States');
    });

    test('tolerates missing country and region', () {
      const p = Place(id: 1, name: 'Nowhere', latitude: 0, longitude: 0);
      expect(p.label, 'Nowhere');
      expect(p.detail, isEmpty);
    });

    test('round-trips through JSON and compares by id', () {
      final place = Place.fromOpenMeteoGeocoding(
        (geocodingJson()['results'] as List).first as Map<String, dynamic>,
      );
      final copy = Place.fromJson(_roundTrip(place.toJson()));
      expect(copy, place);
      expect(copy.label, place.label);
      expect(copy.detail, place.detail);
      expect(copy.latitude, place.latitude);
    });
  });

  group('WeatherReport', () {
    WeatherReport report() => WeatherReport(
          current: CurrentWeather.fromOpenMeteo(openMeteoJson(), locationName: 'Cairo, EG'),
          forecast: DailyForecast.listFromOpenMeteo(openMeteoJson()),
          hourly: HourlyForecast.listFromOpenMeteo(openMeteoJson()),
          fetchedAt: fixtureNow,
        );

    test('knows the local time and date at the location', () {
      expect(report().localNow, DateTime.utc(2026, 12, 15, 12));
      expect(report().localToday, DateTime.utc(2026, 12, 15));
    });

    test('round-trips through JSON without losing anything', () {
      final original = report();
      final copy = WeatherReport.fromJson(_roundTrip(original.toJson()));

      expect(copy.toJson(), original.toJson());
      expect(copy.current.locationName, 'Cairo, EG');
      expect(copy.current.utcOffset, const Duration(hours: 2));
      expect(copy.current.observedAt, fixtureNow);
      expect(copy.forecast, hasLength(3));
      expect(copy.forecast.first.date, DateTime.utc(2026, 12, 16));
      expect(copy.forecast.first.condition.type, ConditionType.lightRain);
      expect(copy.hourly, hasLength(24));
      expect(copy.hourly.first.time, DateTime.utc(2026, 12, 15, 12));
      expect(copy.hourly[6].condition.isNight, isTrue);
      expect(copy.fetchedAt, fixtureNow);
    });

    test('reads reports cached before hourly data existed', () {
      final json = _roundTrip(report().toJson())..remove('hourly');
      expect(WeatherReport.fromJson(json).hourly, isEmpty);
    });

    test('withLocationName keeps the data', () {
      final renamed = report().withLocationName('القاهرة، EG');
      expect(renamed.current.locationName, 'القاهرة، EG');
      expect(renamed.hourly, hasLength(24));
      expect(renamed.forecast, hasLength(3));
    });
  });
}
