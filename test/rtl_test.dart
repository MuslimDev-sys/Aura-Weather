import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/models/place.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/services/weather_api.dart';
import 'package:weather_app/state/app_controller.dart';

class _FakeApi extends WeatherApi {
  @override
  Future<WeatherBundle> fetchWeather(Place place) async => _bundle(place);
}

WeatherBundle _bundle(Place place) {
  final base = DateTime(2026, 12, 9, 14);
  return WeatherBundle(
    place: place,
    current: const CurrentConditions(
      temperature: 18,
      apparentTemperature: 17,
      humidity: 55,
      weatherCode: 2,
      isDay: true,
      precipitation: 0,
      windSpeed: 12,
      windGusts: 20,
      windDirection: 90,
      pressure: 1014,
      cloudCover: 40,
      visibility: 15000,
      dewPoint: 9,
    ),
    hourly: List.generate(
      24,
      (i) => HourlyPoint(
        time: base.add(Duration(hours: i)),
        temperature: 18 + i % 5,
        weatherCode: 2,
        precipitationProbability: 10,
        isDay: true,
      ),
    ),
    daily: List.generate(
      7,
      (i) => DailyPoint(
        date: DateTime(2026, 12, 9).add(Duration(days: i)),
        weatherCode: 2,
        maxTemperature: 21,
        minTemperature: 12,
        sunrise: DateTime(2026, 12, 9, 7, 5),
        sunset: DateTime(2026, 12, 9, 17, 10),
        uvIndexMax: 4,
        precipitationProbabilityMax: 20,
        precipitationSum: 1.2,
        windSpeedMax: 20,
      ),
    ),
    airQuality: const AirQuality(pm25: 8, pm10: 14, europeanAqi: 26, usAqi: 40),
    fetchedAt: DateTime.now(),
    utcOffsetSeconds: 0,
  );
}

Future<AppController> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final controller = AppController(api: _FakeApi());
  await tester.pumpWidget(WeatherApp(controller: controller));
  await controller.init();
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('English is left to right', (tester) async {
    final controller = await _open(tester);
    final element = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(element), TextDirection.ltr);
    expect(find.text('NEXT 24 HOURS'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('Arabic text turns the screen right to left', (tester) async {
    final controller = await _open(tester);
    await controller.setLanguageCode('ar');
    await tester.pumpAndSettle();

    final element = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(element), TextDirection.rtl);
    expect(find.text('الساعات الـ24 القادمة'), findsOneWidget);
    expect(find.text('الآن'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('Arabic layout fits a small phone', (tester) async {
    SharedPreferences.setMockInitialValues({'language_v1': 'ar'});
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = AppController(api: _FakeApi());
    await tester.pumpWidget(WeatherApp(controller: controller));
    await controller.init();
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(find.byType(Scaffold).first)),
        TextDirection.rtl);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('Arabic settings screen fits a small phone', (tester) async {
    final controller = await _open(tester);
    await controller.setLanguageCode('ar');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsWidgets);
    expect(find.text('اللغة'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
