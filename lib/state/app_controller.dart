import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/app_settings.dart';
import '../models/place.dart';
import '../models/weather.dart';
import '../services/storage.dart';
import '../services/weather_api.dart';

class AppController extends ChangeNotifier {
  AppController({WeatherApi? api, Storage? storage})
      : _api = api ?? WeatherApi(),
        _storage = storage ?? Storage();

  final WeatherApi _api;
  final Storage _storage;
  Timer? _timer;

  static const _defaultPlace = Place(
    name: 'London',
    region: 'England',
    country: 'United Kingdom',
    latitude: 51.5074,
    longitude: -0.1278,
  );

  List<Place> _places = [];
  Place? _selected;
  WeatherBundle? _weather;
  bool _initialized = false;
  bool _loading = false;
  bool _locating = false;
  bool _fromCache = false;
  bool _useFahrenheit = false;
  ThemeMode _themeMode = ThemeMode.system;
  AppSeed _seed = AppSeed.blue;
  WindUnit _windUnit = WindUnit.kmh;
  bool _use24Hour = true;
  int _refreshMinutes = 10;
  String _languageCode = 'system';
  String? _error;

  List<Place> get places => List.unmodifiable(_places);
  Place? get selectedPlace => _selected;
  WeatherBundle? get weather => _weather;
  bool get initialized => _initialized;
  bool get loading => _loading;
  bool get locating => _locating;
  bool get fromCache => _fromCache;
  bool get useFahrenheit => _useFahrenheit;
  ThemeMode get themeMode => _themeMode;
  AppSeed get seed => _seed;
  Color get seedColor => _seed.color;
  WindUnit get windUnit => _windUnit;
  bool get use24Hour => _use24Hour;
  int get refreshMinutes => _refreshMinutes;
  String get languageCode => _languageCode;
  Locale? get locale =>
      _languageCode == 'system' ? null : Locale(_languageCode);
  String get apiLanguage {
    if (_languageCode != 'system') return _languageCode;
    return WidgetsBinding.instance.platformDispatcher.locale.languageCode ==
            'ar'
        ? 'ar'
        : 'en';
  }

  String? get error => _error;
  bool get hasData => _weather != null;

  Future<void> init() async {
    try {
      await _storage.init();
      _useFahrenheit = _storage.loadUseFahrenheit();
      _themeMode = _themeModeFromString(_storage.loadThemeMode());
      _seed = AppSeed.fromName(_storage.loadThemeSeed());
      _windUnit = WindUnit.fromName(_storage.loadWindUnit());
      _use24Hour = _storage.loadUse24Hour();
      _refreshMinutes = _storage.loadRefreshMinutes();
      _languageCode = _storage.loadLanguage();
      _places = await _storage.loadPlaces();
      if (_places.isEmpty) {
        _places = [_defaultPlace];
        await _storage.savePlaces(_places);
        _selected = _defaultPlace;
      } else {
        _selected = _storage.loadSelectedPlace();
        if (_selected == null ||
            !_places.any((p) => p.id == _selected!.id)) {
          _selected = _places.first;
        }
      }
      await _storage.saveSelectedPlace(_selected!);
    } catch (_) {
      _places = [_defaultPlace];
      _selected = _defaultPlace;
    }
    _initialized = true;
    notifyListeners();
    await _localizePlaces(apiLanguage);
    await load(showSpinner: true);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = null;
    if (_refreshMinutes <= 0) return;
    _timer = Timer.periodic(Duration(minutes: _refreshMinutes), (_) {
      if (!_loading) load();
    });
  }

  Future<void> load({bool showSpinner = false}) async {
    final place = _selected;
    if (place == null) return;
    if (showSpinner) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final bundle = await _api.fetchWeather(place);
      if (_selected?.id != place.id) return;
      _weather = bundle;
      _fromCache = false;
      _error = null;
      await _storage.saveCache(bundle);
    } on WeatherException catch (e) {
      if (_selected?.id != place.id) return;
      _error = e.message;
      final cached = await _storage.loadCache(place.id);
      if (cached != null) {
        _weather = cached;
        _fromCache = true;
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load();

  Future<void> selectPlace(Place place) async {
    if (_selected?.id == place.id) return;
    _selected = place;
    _weather = await _storage.loadCache(place.id);
    _fromCache = _weather != null;
    _error = null;
    await _storage.saveSelectedPlace(place);
    notifyListeners();
    await load(showSpinner: _weather == null);
  }

  Future<void> addPlace(Place place) async {
    if (!_places.any((p) => p.id == place.id)) {
      _places = [..._places, place];
      await _storage.savePlaces(_places);
    }
    await selectPlace(place);
  }

  Future<void> removePlace(Place place) async {
    _places = _places.where((p) => p.id != place.id).toList();
    await _storage.savePlaces(_places);
    if (_selected?.id == place.id) {
      _weather = null;
      _fromCache = false;
      if (_places.isNotEmpty) {
        _selected = _places.first;
        await _storage.saveSelectedPlace(_selected!);
        _weather = await _storage.loadCache(_selected!.id);
      } else {
        _selected = null;
      }
      notifyListeners();
      if (_selected != null) await load(showSpinner: _weather == null);
    } else {
      notifyListeners();
    }
  }

  Future<String?> useCurrentLocation() async {
    _locating = true;
    _error = null;
    notifyListeners();
    try {
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        throw WeatherException('error:location-off');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw WeatherException('error:location-blocked');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      final place = await _api.reverseGeocode(
          position.latitude, position.longitude,
          language: apiLanguage);
      await addPlace(place);
      return null;
    } on WeatherException catch (e) {
      _error = e.message;
      return e.message;
    } catch (_) {
      const message = 'error:location-failed';
      _error = message;
      return message;
    } finally {
      _locating = false;
      notifyListeners();
    }
  }

  Future<void> setUseFahrenheit(bool value) async {
    if (_useFahrenheit == value) return;
    _useFahrenheit = value;
    notifyListeners();
    await _storage.saveUseFahrenheit(value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode.name);
  }

  Future<void> setSeed(AppSeed seed) async {
    if (_seed == seed) return;
    _seed = seed;
    notifyListeners();
    await _storage.saveThemeSeed(seed.name);
  }

  Future<void> setWindUnit(WindUnit unit) async {
    if (_windUnit == unit) return;
    _windUnit = unit;
    notifyListeners();
    await _storage.saveWindUnit(unit.name);
  }

  Future<void> setUse24Hour(bool value) async {
    if (_use24Hour == value) return;
    _use24Hour = value;
    notifyListeners();
    await _storage.saveUse24Hour(value);
  }

  Future<void> setLanguageCode(String value) async {
    if (_languageCode == value) return;
    _languageCode = value;
    notifyListeners();
    await _storage.saveLanguage(value);
    unawaited(_localizePlaces(value == 'system' ? apiLanguage : value));
  }

  /// Gets the names of the saved places in [language], so the city and the
  /// country change with the app language.
  Future<void> _localizePlaces(String language) async {
    final target = language == 'system' ? apiLanguage : language;
    var changed = false;
    final updated = <Place>[];
    for (final place in _places) {
      if (place.nameLanguage == target) {
        updated.add(place);
        continue;
      }
      final result = await _api.reverseGeocode(
        place.latitude,
        place.longitude,
        language: target,
      );
      if (result.name.isEmpty) {
        updated.add(place);
        continue;
      }
      final localized = Place(
        name: result.name,
        region: result.region,
        country: result.country,
        latitude: place.latitude,
        longitude: place.longitude,
        isCurrentLocation: place.isCurrentLocation,
        nameLanguage: target,
      );
      updated.add(localized);
      if (_selected?.id == place.id) _selected = localized;
      changed = true;
    }
    if (!changed || target != apiLanguage) return;
    _places = updated;
    await _storage.savePlaces(_places);
    if (_selected != null) await _storage.saveSelectedPlace(_selected!);
    notifyListeners();
  }

  Future<void> setRefreshMinutes(int minutes) async {
    if (_refreshMinutes == minutes) return;
    _refreshMinutes = minutes;
    _startTimer();
    notifyListeners();
    await _storage.saveRefreshMinutes(minutes);
  }

  Future<void> clearSavedCities() async {
    await _storage.clearAll();
    _places = [_defaultPlace];
    _selected = _defaultPlace;
    _weather = null;
    await _storage.savePlaces(_places);
    await _storage.saveSelectedPlace(_defaultPlace);
    notifyListeners();
    await load(showSpinner: true);
  }

  List<HourlyPoint> get nextHours {
    final bundle = _weather;
    if (bundle == null || bundle.hourly.isEmpty) return const [];
    final now = bundle.localNow;
    final currentHour = DateTime(now.year, now.month, now.day, now.hour);
    final start =
        bundle.hourly.indexWhere((h) => !h.time.isBefore(currentHour));
    final from = start < 0 ? 0 : start;
    return bundle.hourly.skip(from).take(24).toList();
  }

  static ThemeMode _themeModeFromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  double convertTemperature(double celsius) =>
      _useFahrenheit ? celsius * 9 / 5 + 32 : celsius;

  int temperatureValue(double celsius) => convertTemperature(celsius).round();

  String temperature(double celsius) => '${temperatureValue(celsius)}°';

  String windSpeed(double kmh) {
    final arabic = apiLanguage == 'ar';
    switch (_windUnit) {
      case WindUnit.kmh:
        return '${kmh.round()} ${arabic ? 'كم/س' : 'km/h'}';
      case WindUnit.mph:
        return '${(kmh * 0.621371).round()} ${arabic ? 'ميل/س' : 'mph'}';
      case WindUnit.ms:
        return '${(kmh / 3.6).toStringAsFixed(1)} ${arabic ? 'م/ث' : 'm/s'}';
    }
  }

  String windDirection(double degrees) {
    const labels = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = (((degrees % 360) / 45).round()) % 8;
    return labels[index];
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget.');
    return scope!.notifier!;
  }
}
