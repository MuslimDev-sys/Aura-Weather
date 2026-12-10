import 'place.dart';

double _d(dynamic value) => value is num ? value.toDouble() : 0;
int _i(dynamic value) => value is num ? value.round() : 0;
double? _dn(dynamic value) => value is num ? value.toDouble() : null;
int? _in(dynamic value) => value is num ? value.round() : null;

DateTime _dt(dynamic value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value) ?? DateTime.now();
  }
  return DateTime.now();
}

class CurrentConditions {
  const CurrentConditions({
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.weatherCode,
    required this.isDay,
    required this.precipitation,
    required this.windSpeed,
    required this.windGusts,
    required this.windDirection,
    required this.pressure,
    required this.cloudCover,
    required this.visibility,
    required this.dewPoint,
  });

  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final int weatherCode;
  final bool isDay;
  final double precipitation;
  final double windSpeed;
  final double windGusts;
  final double windDirection;
  final double pressure;
  final double cloudCover;
  final double visibility;
  final double dewPoint;

  factory CurrentConditions.fromJson(Map<String, dynamic> json) =>
      CurrentConditions(
        temperature: _d(json['temperature_2m']),
        apparentTemperature: _d(json['apparent_temperature']),
        humidity: _i(json['relative_humidity_2m']),
        weatherCode: _i(json['weather_code']),
        isDay: _i(json['is_day']) == 1,
        precipitation: _d(json['precipitation']),
        windSpeed: _d(json['wind_speed_10m']),
        windGusts: _d(json['wind_gusts_10m']),
        windDirection: _d(json['wind_direction_10m']),
        pressure: _d(json['pressure_msl']),
        cloudCover: _d(json['cloud_cover']),
        visibility: _d(json['visibility']),
        dewPoint: _d(json['dew_point_2m']),
      );

  Map<String, dynamic> toJson() => {
        'temperature_2m': temperature,
        'apparent_temperature': apparentTemperature,
        'relative_humidity_2m': humidity,
        'weather_code': weatherCode,
        'is_day': isDay ? 1 : 0,
        'precipitation': precipitation,
        'wind_speed_10m': windSpeed,
        'wind_gusts_10m': windGusts,
        'wind_direction_10m': windDirection,
        'pressure_msl': pressure,
        'cloud_cover': cloudCover,
        'visibility': visibility,
        'dew_point_2m': dewPoint,
      };
}

class HourlyPoint {
  const HourlyPoint({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.precipitationProbability,
    required this.isDay,
  });

  final DateTime time;
  final double temperature;
  final int weatherCode;
  final int precipitationProbability;
  final bool isDay;

  factory HourlyPoint.fromJson(Map<String, dynamic> json) => HourlyPoint(
        time: _dt(json['time']),
        temperature: _d(json['temperature']),
        weatherCode: _i(json['weather_code']),
        precipitationProbability: _i(json['precipitation_probability']),
        isDay: _i(json['is_day']) == 1,
      );

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'temperature': temperature,
        'weather_code': weatherCode,
        'precipitation_probability': precipitationProbability,
        'is_day': isDay ? 1 : 0,
      };
}

class DailyPoint {
  const DailyPoint({
    required this.date,
    required this.weatherCode,
    required this.maxTemperature,
    required this.minTemperature,
    required this.sunrise,
    required this.sunset,
    required this.uvIndexMax,
    required this.precipitationProbabilityMax,
    required this.precipitationSum,
    required this.windSpeedMax,
  });

  final DateTime date;
  final int weatherCode;
  final double maxTemperature;
  final double minTemperature;
  final DateTime sunrise;
  final DateTime sunset;
  final double uvIndexMax;
  final int precipitationProbabilityMax;
  final double precipitationSum;
  final double windSpeedMax;

  factory DailyPoint.fromJson(Map<String, dynamic> json) => DailyPoint(
        date: _dt(json['date']),
        weatherCode: _i(json['weather_code']),
        maxTemperature: _d(json['temperature_2m_max']),
        minTemperature: _d(json['temperature_2m_min']),
        sunrise: _dt(json['sunrise']),
        sunset: _dt(json['sunset']),
        uvIndexMax: _d(json['uv_index_max']),
        precipitationProbabilityMax: _i(json['precipitation_probability_max']),
        precipitationSum: _d(json['precipitation_sum']),
        windSpeedMax: _d(json['wind_speed_10m_max']),
      );

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'weather_code': weatherCode,
        'temperature_2m_max': maxTemperature,
        'temperature_2m_min': minTemperature,
        'sunrise': sunrise.toIso8601String(),
        'sunset': sunset.toIso8601String(),
        'uv_index_max': uvIndexMax,
        'precipitation_probability_max': precipitationProbabilityMax,
        'precipitation_sum': precipitationSum,
        'wind_speed_10m_max': windSpeedMax,
      };
}

class AirQuality {
  const AirQuality({this.pm25, this.pm10, this.europeanAqi, this.usAqi});

  final double? pm25;
  final double? pm10;
  final int? europeanAqi;
  final int? usAqi;

  factory AirQuality.fromJson(Map<String, dynamic> json) => AirQuality(
        pm25: _dn(json['pm2_5']),
        pm10: _dn(json['pm10']),
        europeanAqi: _in(json['european_aqi']),
        usAqi: _in(json['us_aqi']),
      );

  Map<String, dynamic> toJson() => {
        'pm2_5': pm25,
        'pm10': pm10,
        'european_aqi': europeanAqi,
        'us_aqi': usAqi,
      };
}

class WeatherBundle {
  const WeatherBundle({
    required this.place,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
    required this.utcOffsetSeconds,
    this.airQuality,
  });

  final Place place;
  final CurrentConditions current;
  final List<HourlyPoint> hourly;
  final List<DailyPoint> daily;
  final DateTime fetchedAt;
  final int utcOffsetSeconds;
  final AirQuality? airQuality;

  DateTime get localNow =>
      DateTime.now().toUtc().add(Duration(seconds: utcOffsetSeconds));

  DailyPoint? get today => daily.isEmpty ? null : daily.first;

  Map<String, dynamic> toJson() => {
        'place': place.toJson(),
        'current': current.toJson(),
        'hourly': hourly.map((e) => e.toJson()).toList(),
        'daily': daily.map((e) => e.toJson()).toList(),
        'fetched_at': fetchedAt.toIso8601String(),
        'utc_offset_seconds': utcOffsetSeconds,
        'air_quality': airQuality?.toJson(),
      };

  factory WeatherBundle.fromJson(Map<String, dynamic> json) => WeatherBundle(
        place: Place.fromJson(json['place'] as Map<String, dynamic>),
        current: CurrentConditions.fromJson(
            json['current'] as Map<String, dynamic>),
        hourly: (json['hourly'] as List<dynamic>? ?? [])
            .map((e) => HourlyPoint.fromJson(e as Map<String, dynamic>))
            .toList(),
        daily: (json['daily'] as List<dynamic>? ?? [])
            .map((e) => DailyPoint.fromJson(e as Map<String, dynamic>))
            .toList(),
        fetchedAt: _dt(json['fetched_at']),
        utcOffsetSeconds: _i(json['utc_offset_seconds']),
        airQuality: json['air_quality'] is Map<String, dynamic>
            ? AirQuality.fromJson(json['air_quality'] as Map<String, dynamic>)
            : null,
      );
}
