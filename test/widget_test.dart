import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/l10n/app_strings_ar.dart';
import 'package:weather_app/l10n/app_strings_en.dart';
import 'package:weather_app/models/place.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/theme/weather_palette.dart';
import 'package:weather_app/utils/weather_visuals.dart';

const _en = AppStringsEn(Locale('en'));
const _ar = AppStringsAr(Locale('ar'));

void main() {
  group('weather descriptions', () {
    test('maps common WMO codes to text', () {
      expect(_en.weatherDescription(0), 'Clear sky');
      expect(_en.weatherDescription(3), 'Overcast');
      expect(_en.weatherDescription(61), 'Light rain');
      expect(_en.weatherDescription(95), 'Thunderstorm');
      expect(_en.weatherDescription(1234), 'Unknown weather');
    });

    test('maps weather text to Arabic', () {
      expect(_ar.weatherDescription(0), 'سماء صافية');
      expect(_ar.weatherDescription(61), 'مطر خفيف');
      expect(_ar.weatherDescription(95), 'عاصفة رعدية');
      expect(_ar.day, 'نهار');
      expect(_ar.daylight, 'النهار');
    });

    test('marks rain and snow codes', () {
      expect(isRainCode(63), isTrue);
      expect(isRainCode(0), isFalse);
      expect(isSnowCode(75), isTrue);
      expect(isSnowCode(63), isFalse);
    });

    test('labels wind direction in compass points', () {
      expect(_en.windDirection(0), 'N');
      expect(_en.windDirection(90), 'E');
      expect(_en.windDirection(225), 'SW');
      expect(_en.windDirection(350), 'N');
      expect(_ar.windDirection(90), 'شرقي');
    });

    test('all icons share one color in each theme', () {
      final light = WeatherPalette.fromScheme(
          ColorScheme.fromSeed(seedColor: Colors.blue));
      final dark = WeatherPalette.fromScheme(ColorScheme.fromSeed(
          seedColor: Colors.blue, brightness: Brightness.dark));
      expect(light.icon, isNot(Colors.black));
      expect(light.icon, isNot(light.foreground));
      expect(dark.icon.computeLuminance(), greaterThan(0.5));
    });

    test('grades UV and air quality values', () {
      expect(_en.uvLabel(1), 'Low');
      expect(_en.uvLabel(7), 'High');
      expect(_en.uvLabel(12), 'Extreme');
      expect(_en.aqiLabel(10), 'Good');
      expect(_en.aqiLabel(90), 'Very poor');
      expect(_ar.uvLabel(1), 'منخفض');
      expect(_ar.aqiLabel(10), 'جيد');
      expect(_ar.humidityLabel(85), 'رطب جدًا');
    });
  });

  test('Place survives a JSON round trip', () {
    const place = Place(
      name: 'Tokyo',
      region: 'Tokyo',
      country: 'Japan',
      latitude: 35.6895,
      longitude: 139.6917,
    );
    final copy = Place.fromJson(place.toJson());
    expect(copy.name, place.name);
    expect(copy.latitude, closeTo(place.latitude, 1e-9));
    expect(copy.subtitle, 'Japan');
  });

  test('WeatherBundle survives a JSON round trip', () {
    final bundle = WeatherBundle(
      place: const Place(name: 'Paris', latitude: 48.85, longitude: 2.35),
      current: const CurrentConditions(
        temperature: 12.5,
        apparentTemperature: 11,
        humidity: 70,
        weatherCode: 61,
        isDay: true,
        precipitation: 0.4,
        windSpeed: 14,
        windGusts: 22,
        windDirection: 180,
        pressure: 1012,
        cloudCover: 80,
        visibility: 12000,
        dewPoint: 8,
      ),
      hourly: [
        HourlyPoint(
          time: DateTime(2026, 12, 9, 14),
          temperature: 13,
          weatherCode: 61,
          precipitationProbability: 55,
          isDay: true,
        ),
      ],
      daily: [
        DailyPoint(
          date: DateTime(2026, 12, 9),
          weatherCode: 61,
          maxTemperature: 14,
          minTemperature: 7,
          sunrise: DateTime(2026, 12, 9, 8, 10),
          sunset: DateTime(2026, 12, 9, 17, 2),
          uvIndexMax: 1.4,
          precipitationProbabilityMax: 70,
          precipitationSum: 3.2,
          windSpeedMax: 24,
        ),
      ],
      airQuality: const AirQuality(pm25: 8.4, pm10: 14, europeanAqi: 26),
      fetchedAt: DateTime(2026, 12, 9, 14, 5),
      utcOffsetSeconds: 3600,
    );

    final copy = WeatherBundle.fromJson(bundle.toJson());
    expect(copy.place.name, 'Paris');
    expect(copy.current.weatherCode, 61);
    expect(copy.hourly.single.precipitationProbability, 55);
    expect(copy.daily.single.sunrise.hour, 8);
    expect(copy.airQuality?.europeanAqi, 26);
    expect(copy.utcOffsetSeconds, 3600);
    expect(copy.today?.maxTemperature, 14);
  });
}
