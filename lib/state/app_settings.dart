import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../models/place.dart';
import '../models/units.dart';
import '../services/storage.dart';

/// User preferences and saved cities, persisted across launches.
class AppSettings extends ChangeNotifier {
  AppSettings({
    required this._store,
    this._units = Units.metric,
    this._languageCode,
    List<Place> places = const [],
    this._selected,
  }) : _places = [...places];

  /// Reads saved settings; anything missing or unreadable gets a default.
  static Future<AppSettings> load(
    KeyValueStore store, {
    Units defaultUnits = Units.metric,
  }) async {
    Future<String?> read(String key) async {
      try {
        return await store.read(key);
      } catch (_) {
        return null;
      }
    }

    final units = Units.values.asNameMap()[await read(_unitsKey)] ?? defaultUnits;
    final language = await read(_languageKey);

    var places = <Place>[];
    try {
      final raw = await read(_placesKey);
      if (raw != null) {
        places = [
          for (final p in jsonDecode(raw) as List<dynamic>)
            Place.fromJson(p as Map<String, dynamic>),
        ];
      }
    } catch (_) {}

    final selectedId = int.tryParse(await read(_selectedKey) ?? '');
    return AppSettings(
      store: store,
      units: units,
      languageCode: supportedLanguages.contains(language) ? language : null,
      places: places,
      selected: places.where((p) => p.id == selectedId).firstOrNull,
    );
  }

  static const supportedLanguages = ['en', 'ar'];

  static const _unitsKey = 'settings.units';
  static const _languageKey = 'settings.language';
  static const _placesKey = 'places.saved';
  static const _selectedKey = 'places.selected';

  final KeyValueStore _store;
  Units _units;
  String? _languageCode;
  final List<Place> _places;
  Place? _selected;

  Units get units => _units;

  /// 'en' or 'ar'; null follows the device language.
  String? get languageCode => _languageCode;

  /// The forced app locale, or null to follow the device.
  Locale? get locale => _languageCode == null ? null : Locale(_languageCode!);

  /// Saved cities, in the order they were added.
  List<Place> get places => List.unmodifiable(_places);

  /// The city being shown, or null for the device's current location.
  Place? get selected => _selected;

  void setUnits(Units units) {
    if (units == _units) return;
    _units = units;
    _write(_unitsKey, units.name);
    notifyListeners();
  }

  void setLanguage(String? languageCode) {
    final code = supportedLanguages.contains(languageCode) ? languageCode : null;
    if (code == _languageCode) return;
    _languageCode = code;
    code == null ? _delete(_languageKey) : _write(_languageKey, code);
    notifyListeners();
  }

  /// Shows [place], or the current location when null.
  void select(Place? place) {
    if (place == _selected) return;
    _selected = place;
    _write(_selectedKey, place == null ? 'current' : '${place.id}');
    notifyListeners();
  }

  /// Saves [place] (at [index], or last) unless it is already saved.
  void addPlace(Place place, {int? index}) {
    if (_places.contains(place)) return;
    _places.insert((index ?? _places.length).clamp(0, _places.length), place);
    _savePlaces();
    notifyListeners();
  }

  /// Removes [place] and returns where it was, for undo; -1 if not saved.
  /// If it was selected, the current location is selected instead.
  int removePlace(Place place) {
    final index = _places.indexOf(place);
    if (index < 0) return -1;
    _places.removeAt(index);
    _savePlaces();
    if (_selected == place) {
      _selected = null;
      _write(_selectedKey, 'current');
    }
    notifyListeners();
    return index;
  }

  void _savePlaces() =>
      _write(_placesKey, jsonEncode([for (final p in _places) p.toJson()]));

  // Saving is fire-and-forget: a storage failure must not break the UI.
  void _write(String key, String value) =>
      unawaited(_store.write(key, value).catchError((Object _) {}));

  void _delete(String key) =>
      unawaited(_store.delete(key).catchError((Object _) {}));
}
