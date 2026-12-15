import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:weather_checker_app/l10n/app_localizations.dart';
import 'package:weather_checker_app/models/units.dart';
import 'package:weather_checker_app/models/weather_condition.dart';
import 'package:weather_checker_app/utils/format.dart';

WeatherFormat _format(String language, [Units units = Units.metric]) =>
    WeatherFormat(
      l10n: lookupAppLocalizations(Locale(language)),
      locale: language,
      units: units,
    );

void main() {
  setUpAll(() async {
    // The app gets these from flutter_localizations; plain tests load them.
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  test('convertTemperature', () {
    expect(convertTemperature(21.5, Units.metric), 21.5);
    expect(convertTemperature(100, Units.imperial), 212);
    expect(convertTemperature(-40, Units.imperial), -40);
  });

  test('compassIndex covers the full circle', () {
    expect(compassIndex(0), 0);
    expect(compassIndex(44), 1);
    expect(compassIndex(90), 2);
    expect(compassIndex(230), 5);
    expect(compassIndex(337), 7);
    expect(compassIndex(350), 0);
    expect(compassIndex(720), 0);
    expect(compassIndex(-90), 6);
  });

  group('WeatherFormat in English', () {
    final en = _format('en');

    test('temperature converts and rounds', () {
      expect(en.temperature(21.6), '22°');
      expect(en.temperature(-0.4), '0°');
      expect(_format('en', Units.imperial).temperature(100), '212°');
      expect(_format('en', Units.imperial).temperature(-40), '-40°');
    });

    test('wind speed and direction', () {
      expect(en.windSpeed(10), '36 km/h');
      expect(_format('en', Units.imperial).windSpeed(10), '22 mph');
      expect(en.windFrom(230), 'from SW');
      expect(en.windFrom(350), 'from N');
    });

    test('dayLabel names days relative to today', () {
      final today = DateTime.utc(2026, 12, 15); // Tuesday
      expect(en.dayLabel(today, today), 'Today');
      expect(en.dayLabel(DateTime.utc(2026, 12, 16), today), 'Tomorrow');
      expect(en.dayLabel(DateTime.utc(2026, 12, 17), today), 'Thursday');
      expect(en.dayLabel(DateTime.utc(2027, 1, 1), DateTime.utc(2026, 12, 30)), 'Friday');
    });

    test('dates and hours', () {
      expect(en.shortDate(DateTime.utc(2026, 12, 16)), 'Dec 16');
      expect(en.hour(DateTime.utc(2026, 12, 15, 15)), '3 PM');
      expect(en.hour(DateTime.utc(2026, 12, 15)), '12 AM');
    });

    test('every condition has a name', () {
      for (final type in ConditionType.values) {
        expect(en.condition(type), isNotEmpty, reason: type.name);
      }
      expect(en.condition(ConditionType.mostlyCloudy), 'Mostly cloudy');
    });
  });

  group('WeatherFormat in Arabic', () {
    final ar = _format('ar');

    test('uses Arabic words with Western digits', () {
      expect(ar.temperature(21.6), '22°');
      expect(ar.windSpeed(10), '36 كم/س');
      expect(ar.windFrom(315), 'شمالية غربية');
      expect(ar.windFrom(90), 'شرقية');
      expect(ar.condition(ConditionType.lightRain), 'مطر خفيف');
    });

    test('day names, dates and hours', () {
      final today = DateTime.utc(2026, 12, 15);
      expect(ar.dayLabel(today, today), 'اليوم');
      expect(ar.dayLabel(DateTime.utc(2026, 12, 16), today), 'غداً');
      expect(ar.dayLabel(DateTime.utc(2026, 12, 17), today), 'الخميس');
      expect(ar.shortDate(DateTime.utc(2026, 12, 16)), contains('16'));
      expect(ar.shortDate(DateTime.utc(2026, 12, 16)), contains('ديسمبر'));
      expect(ar.hour(DateTime.utc(2026, 12, 15, 15)), contains('3'));
      expect(ar.hour(DateTime.utc(2026, 12, 15, 15)), contains('م'));
    });

    test('every condition has a different Arabic name', () {
      final names = {for (final t in ConditionType.values) ar.condition(t)};
      expect(names, hasLength(ConditionType.values.length));
    });

    test('Arabic plural forms for the forecast title', () {
      final l10n = lookupAppLocalizations(const Locale('ar'));
      expect(l10n.dailyForecastTitle(1), 'توقعات يوم واحد');
      expect(l10n.dailyForecastTitle(2), 'توقعات يومين');
      expect(l10n.dailyForecastTitle(3), 'توقعات 3 أيام');
    });
  });

  test('every English condition name is different too', () {
    final en = _format('en');
    final names = {for (final t in ConditionType.values) en.condition(t)};
    expect(names, hasLength(ConditionType.values.length));
  });

  test('Units.forCountry picks Fahrenheit only where it is used', () {
    expect(Units.forCountry('US'), Units.imperial);
    expect(Units.forCountry('GB'), Units.metric);
    expect(Units.forCountry(null), Units.metric);
  });
}
