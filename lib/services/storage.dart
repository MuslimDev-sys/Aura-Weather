import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/place.dart';
import '../models/weather.dart';

class Storage {
  SharedPreferences? _prefs;

  static const _placesKey = 'places_v1';
  static const _selectedKey = 'selected_place_v1';
  static const _unitKey = 'use_fahrenheit_v1';
  static const _themeKey = 'theme_mode_v1';
  static const _cacheKey = 'weather_cache_v1';
  static const _seedKey = 'theme_seed_v1';
  static const _windUnitKey = 'wind_unit_v1';
  static const _timeFormatKey = 'use_24_hour_v1';
  static const _refreshKey = 'refresh_minutes_v1';
  static const _languageKey = 'language_v1';

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('Call Storage.init() before you use it.');
    }
    return prefs;
  }

  Future<List<Place>> loadPlaces() async {
    final raw = _p.getString(_placesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(Place.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> savePlaces(List<Place> places) async {
    await _p.setString(
        _placesKey, jsonEncode(places.map((e) => e.toJson()).toList()));
  }

  Place? loadSelectedPlace() {
    final raw = _p.getString(_selectedKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Place.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSelectedPlace(Place place) async {
    await _p.setString(_selectedKey, jsonEncode(place.toJson()));
  }

  bool loadUseFahrenheit() => _p.getBool(_unitKey) ?? false;

  Future<void> saveUseFahrenheit(bool value) async {
    await _p.setBool(_unitKey, value);
  }

  String loadThemeMode() => _p.getString(_themeKey) ?? 'system';

  Future<void> saveThemeMode(String value) async {
    await _p.setString(_themeKey, value);
  }

  String loadThemeSeed() => _p.getString(_seedKey) ?? 'blue';

  Future<void> saveThemeSeed(String value) async {
    await _p.setString(_seedKey, value);
  }

  String loadWindUnit() => _p.getString(_windUnitKey) ?? 'kmh';

  Future<void> saveWindUnit(String value) async {
    await _p.setString(_windUnitKey, value);
  }

  bool loadUse24Hour() => _p.getBool(_timeFormatKey) ?? true;

  Future<void> saveUse24Hour(bool value) async {
    await _p.setBool(_timeFormatKey, value);
  }

  String loadLanguage() => _p.getString(_languageKey) ?? 'system';

  Future<void> saveLanguage(String value) async {
    await _p.setString(_languageKey, value);
  }

  int loadRefreshMinutes() => _p.getInt(_refreshKey) ?? 10;

  Future<void> saveRefreshMinutes(int value) async {
    await _p.setInt(_refreshKey, value);
  }

  Future<void> saveCache(WeatherBundle bundle) async {
    final raw = _p.getString(_cacheKey);
    Map<String, dynamic> map = {};
    if (raw != null && raw.isNotEmpty) {
      try {
        map = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {
        map = {};
      }
    }
    map[bundle.place.id] = bundle.toJson();
    await _p.setString(_cacheKey, jsonEncode(map));
  }

  Future<WeatherBundle?> loadCache(String placeId) async {
    final raw = _p.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final entry = map[placeId];
      if (entry is! Map<String, dynamic>) return null;
      return WeatherBundle.fromJson(entry);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAll() async {
    await _p.remove(_placesKey);
    await _p.remove(_selectedKey);
    await _p.remove(_cacheKey);
  }
}
