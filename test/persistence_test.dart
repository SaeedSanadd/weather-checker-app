import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_checker_app/models/current_weather.dart';
import 'package:weather_checker_app/models/daily_forecast.dart';
import 'package:weather_checker_app/models/hourly_forecast.dart';
import 'package:weather_checker_app/models/place.dart';
import 'package:weather_checker_app/models/units.dart';
import 'package:weather_checker_app/models/weather_report.dart';
import 'package:weather_checker_app/services/storage.dart';
import 'package:weather_checker_app/services/weather_cache.dart';
import 'package:weather_checker_app/state/app_settings.dart';

import 'fixtures.dart';

const _alexandria = Place(
  id: 361058,
  name: 'Alexandria',
  latitude: 31.2,
  longitude: 29.92,
  countryCode: 'EG',
  country: 'Egypt',
);
const _paris = Place(
  id: 2988507,
  name: 'Paris',
  latitude: 48.85,
  longitude: 2.35,
  countryCode: 'FR',
);

WeatherReport _report({String name = 'Cairo, EG'}) => WeatherReport(
      current: CurrentWeather.fromOpenMeteo(openMeteoJson(), locationName: name),
      forecast: DailyForecast.listFromOpenMeteo(openMeteoJson()),
      hourly: HourlyForecast.listFromOpenMeteo(openMeteoJson()),
      fetchedAt: fixtureNow,
    );

/// A store whose every call fails, like storage that is full or blocked.
class _BrokenStore implements KeyValueStore {
  @override
  Future<String?> read(String key) async => throw StateError('broken');

  @override
  Future<void> write(String key, String value) async => throw StateError('broken');

  @override
  Future<void> delete(String key) async => throw StateError('broken');
}

/// Lets queued fire-and-forget writes finish.
Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('WeatherCache', () {
    test('keeps one report per location', () async {
      final cache = WeatherCache(MemoryStore());
      await cache.save(null, _report());
      await cache.save(_alexandria, _report(name: 'Alexandria, EG'));

      expect((await cache.load(null))?.current.locationName, 'Cairo, EG');
      expect((await cache.load(_alexandria))?.current.locationName, 'Alexandria, EG');
      expect(await cache.load(_paris), isNull);
    });

    test('restores the whole report', () async {
      final cache = WeatherCache(MemoryStore());
      await cache.save(null, _report());
      final loaded = (await cache.load(null))!;

      expect(loaded.toJson(), _report().toJson());
      expect(loaded.hourly, hasLength(24));
      expect(loaded.forecast, hasLength(3));
    });

    test('remove forgets a place', () async {
      final cache = WeatherCache(MemoryStore());
      await cache.save(_alexandria, _report());
      await cache.remove(_alexandria);
      expect(await cache.load(_alexandria), isNull);
    });

    test('ignores corrupt entries and other format versions', () async {
      final store = MemoryStore({
        WeatherCache.keyFor(null): '{not json',
        WeatherCache.keyFor(_alexandria): jsonEncode({
          'version': WeatherCache.formatVersion + 1,
          'report': _report().toJson(),
        }),
        WeatherCache.keyFor(_paris): jsonEncode({
          'version': WeatherCache.formatVersion,
          'report': {'current': 'nope'},
        }),
      });
      final cache = WeatherCache(store);

      expect(await cache.load(null), isNull);
      expect(await cache.load(_alexandria), isNull);
      expect(await cache.load(_paris), isNull);
    });

    test('never throws when storage fails', () async {
      final cache = WeatherCache(_BrokenStore());
      await cache.save(null, _report());
      expect(await cache.load(null), isNull);
      await cache.remove(_alexandria);
    });
  });

  group('AppSettings', () {
    test('starts with defaults when nothing is saved', () async {
      final settings = await AppSettings.load(MemoryStore());
      expect(settings.units, Units.metric);
      expect(settings.languageCode, isNull);
      expect(settings.locale, isNull);
      expect(settings.places, isEmpty);
      expect(settings.selected, isNull);

      final us = await AppSettings.load(MemoryStore(), defaultUnits: Units.imperial);
      expect(us.units, Units.imperial);
    });

    test('saves everything and loads it back', () async {
      final store = MemoryStore();
      final settings = await AppSettings.load(store);
      settings
        ..setUnits(Units.imperial)
        ..setLanguage('ar')
        ..addPlace(_alexandria)
        ..addPlace(_paris)
        ..select(_paris);
      await _flush();

      final reloaded = await AppSettings.load(store);
      expect(reloaded.units, Units.imperial);
      expect(reloaded.languageCode, 'ar');
      expect(reloaded.locale?.languageCode, 'ar');
      expect(reloaded.places, [_alexandria, _paris]);
      expect(reloaded.places.first.label, 'Alexandria, EG');
      expect(reloaded.selected, _paris);
    });

    test('a saved language overrides the device; null follows it again', () async {
      final store = MemoryStore();
      final settings = await AppSettings.load(store);
      settings.setLanguage('ar');
      settings.setLanguage(null);
      await _flush();

      expect(settings.languageCode, isNull);
      expect((await AppSettings.load(store)).languageCode, isNull);
    });

    test('rejects languages the app does not have', () async {
      final settings = AppSettings(store: MemoryStore());
      settings.setLanguage('fr');
      expect(settings.languageCode, isNull);

      final store = MemoryStore({'settings.language': 'de'});
      expect((await AppSettings.load(store)).languageCode, isNull);
    });

    test('notifies listeners only on real changes', () {
      final settings = AppSettings(store: MemoryStore());
      var notifications = 0;
      settings.addListener(() => notifications++);

      settings.setUnits(Units.metric); // unchanged
      settings.select(null); // unchanged
      expect(notifications, 0);

      settings.setUnits(Units.imperial);
      settings.addPlace(_paris);
      settings.addPlace(_paris); // already saved
      settings.select(_paris);
      expect(notifications, 3);
      expect(settings.places, [_paris]);
    });

    test('removing the shown city switches to the current location', () async {
      final store = MemoryStore();
      final settings = AppSettings(store: store, places: [_alexandria, _paris]);
      settings.select(_paris);

      expect(settings.removePlace(_paris), 1);
      expect(settings.selected, isNull);
      expect(settings.places, [_alexandria]);
      expect(settings.removePlace(_paris), -1);

      // Undo puts it back where it was.
      settings.addPlace(_paris, index: 0);
      expect(settings.places, [_paris, _alexandria]);
      await _flush();
      expect((await AppSettings.load(store)).places, [_paris, _alexandria]);
    });

    test('the places list cannot be changed from outside', () {
      final settings = AppSettings(store: MemoryStore(), places: [_paris]);
      expect(() => settings.places.add(_alexandria), throwsUnsupportedError);
    });

    test('survives unreadable or failing storage', () async {
      final garbage = MemoryStore({
        'settings.units': 'kelvin',
        'places.saved': '[{"id": "x"}]',
        'places.selected': '12345',
      });
      final settings = await AppSettings.load(garbage);
      expect(settings.units, Units.metric);
      expect(settings.places, isEmpty);
      expect(settings.selected, isNull);

      final broken = await AppSettings.load(_BrokenStore());
      broken
        ..setUnits(Units.imperial)
        ..addPlace(_paris)
        ..setLanguage(null);
      await _flush();
      expect(broken.units, Units.imperial);
    });
  });
}
