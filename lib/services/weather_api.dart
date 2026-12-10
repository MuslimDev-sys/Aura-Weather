import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/place.dart';
import '../models/weather.dart';

class WeatherException implements Exception {
  WeatherException(this.message);
  final String message;
  @override
  String toString() => message;
}

class WeatherApi {
  WeatherApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _forecastHost = 'api.open-meteo.com';
  static const _geocodeHost = 'geocoding-api.open-meteo.com';
  static const _airHost = 'air-quality-api.open-meteo.com';

  Future<dynamic> _get(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw WeatherException('error:http:${response.statusCode}');
      }
      return jsonDecode(response.body);
    } on WeatherException {
      rethrow;
    } on TimeoutException {
      throw WeatherException('error:timeout');
    } catch (_) {
      throw WeatherException('error:network');
    }
  }

  Future<List<Place>> searchPlaces(String query, {String language = 'en'}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final data = await _get(Uri.https(_geocodeHost, '/v1/search', {
      'name': trimmed,
      'count': '10',
      'language': language,
      'format': 'json',
    })) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>? ?? const [];
    return results
        .whereType<Map<String, dynamic>>()
        .map((json) => Place(
              name: json['name'] as String? ?? '',
              region: json['admin1'] as String?,
              country: json['country'] as String?,
              latitude: (json['latitude'] as num).toDouble(),
              longitude: (json['longitude'] as num).toDouble(),
              nameLanguage: language,
            ))
        .toList();
  }

  Future<Place> reverseGeocode(double latitude, double longitude,
      {String language = 'en'}) async {
    try {
      final data = await _get(Uri.https(
        'api.bigdatacloud.net',
        '/data/reverse-geocode-client',
        {
          'latitude': '$latitude',
          'longitude': '$longitude',
          'localityLanguage': language,
        },
      )) as Map<String, dynamic>;
      final name = (data['city'] as String?)?.trim().isNotEmpty == true
          ? data['city'] as String
          : (data['locality'] as String?)?.trim().isNotEmpty == true
              ? data['locality'] as String
              : (data['principalSubdivision'] as String?) ?? '';
      return Place(
        name: name,
        region: data['principalSubdivision'] as String?,
        country: data['countryName'] as String?,
        latitude: latitude,
        longitude: longitude,
        isCurrentLocation: true,
        nameLanguage: language,
      );
    } catch (_) {
      return Place(
        name: '',
        latitude: latitude,
        longitude: longitude,
        isCurrentLocation: true,
        nameLanguage: language,
      );
    }
  }

  Future<WeatherBundle> fetchWeather(Place place) async {
    final data = await _get(Uri.https(_forecastHost, '/v1/forecast', {
      'latitude': '${place.latitude}',
      'longitude': '${place.longitude}',
      'current': [
        'temperature_2m',
        'relative_humidity_2m',
        'apparent_temperature',
        'is_day',
        'precipitation',
        'weather_code',
        'cloud_cover',
        'pressure_msl',
        'wind_speed_10m',
        'wind_direction_10m',
        'wind_gusts_10m',
        'dew_point_2m',
        'visibility',
      ].join(','),
      'hourly': [
        'temperature_2m',
        'weather_code',
        'precipitation_probability',
        'is_day',
      ].join(','),
      'daily': [
        'weather_code',
        'temperature_2m_max',
        'temperature_2m_min',
        'sunrise',
        'sunset',
        'uv_index_max',
        'precipitation_probability_max',
        'precipitation_sum',
        'wind_speed_10m_max',
      ].join(','),
      'timezone': 'auto',
      'forecast_days': '7',
      'past_hours': '0',
      'temperature_unit': 'celsius',
      'wind_speed_unit': 'kmh',
    })) as Map<String, dynamic>;

    final currentJson = data['current'] as Map<String, dynamic>? ?? const {};
    final offset = (data['utc_offset_seconds'] as num?)?.toInt() ?? 0;

    final hourlyJson = data['hourly'] as Map<String, dynamic>? ?? const {};
    final hourlyTimes = hourlyJson['time'] as List<dynamic>? ?? const [];
    final hourlyTemps = hourlyJson['temperature_2m'] as List<dynamic>? ?? const [];
    final hourlyCodes = hourlyJson['weather_code'] as List<dynamic>? ?? const [];
    final hourlyPrecip =
        hourlyJson['precipitation_probability'] as List<dynamic>? ?? const [];
    final hourlyDay = hourlyJson['is_day'] as List<dynamic>? ?? const [];
    final hourly = <HourlyPoint>[];
    for (var i = 0; i < hourlyTimes.length; i++) {
      final time = DateTime.tryParse('${hourlyTimes[i]}');
      if (time == null) continue;
      hourly.add(HourlyPoint(
        time: time,
        temperature: i < hourlyTemps.length && hourlyTemps[i] is num
            ? (hourlyTemps[i] as num).toDouble()
            : 0,
        weatherCode: i < hourlyCodes.length && hourlyCodes[i] is num
            ? (hourlyCodes[i] as num).toInt()
            : 0,
        precipitationProbability:
            i < hourlyPrecip.length && hourlyPrecip[i] is num
                ? (hourlyPrecip[i] as num).toInt()
                : 0,
        isDay: i < hourlyDay.length && hourlyDay[i] is num
            ? (hourlyDay[i] as num).toInt() == 1
            : true,
      ));
    }

    final dailyJson = data['daily'] as Map<String, dynamic>? ?? const {};
    final dailyDates = dailyJson['time'] as List<dynamic>? ?? const [];
    final daily = <DailyPoint>[];
    double dailyValue(String key, int i) {
      final list = dailyJson[key] as List<dynamic>? ?? const [];
      if (i < list.length && list[i] is num) return (list[i] as num).toDouble();
      return 0;
    }

    for (var i = 0; i < dailyDates.length; i++) {
      final date = DateTime.tryParse('${dailyDates[i]}');
      if (date == null) continue;
      final sunriseList = dailyJson['sunrise'] as List<dynamic>? ?? const [];
      final sunsetList = dailyJson['sunset'] as List<dynamic>? ?? const [];
      daily.add(DailyPoint(
        date: date,
        weatherCode: dailyValue('weather_code', i).round(),
        maxTemperature: dailyValue('temperature_2m_max', i),
        minTemperature: dailyValue('temperature_2m_min', i),
        sunrise: i < sunriseList.length
            ? DateTime.tryParse('${sunriseList[i]}') ?? date
            : date,
        sunset: i < sunsetList.length
            ? DateTime.tryParse('${sunsetList[i]}') ?? date
            : date,
        uvIndexMax: dailyValue('uv_index_max', i),
        precipitationProbabilityMax:
            dailyValue('precipitation_probability_max', i).round(),
        precipitationSum: dailyValue('precipitation_sum', i),
        windSpeedMax: dailyValue('wind_speed_10m_max', i),
      ));
    }

    return WeatherBundle(
      place: place,
      current: CurrentConditions.fromJson(currentJson),
      hourly: hourly,
      daily: daily,
      fetchedAt: DateTime.now(),
      utcOffsetSeconds: offset,
      airQuality: await _fetchAirQuality(place),
    );
  }

  Future<AirQuality?> _fetchAirQuality(Place place) async {
    try {
      final data = await _get(Uri.https(_airHost, '/v1/air-quality', {
        'latitude': '${place.latitude}',
        'longitude': '${place.longitude}',
        'current': 'pm2_5,pm10,european_aqi,us_aqi',
        'timezone': 'auto',
      })) as Map<String, dynamic>;
      final currentJson = data['current'] as Map<String, dynamic>?;
      if (currentJson == null) return null;
      return AirQuality.fromJson(currentJson);
    } catch (_) {
      return null;
    }
  }
}
