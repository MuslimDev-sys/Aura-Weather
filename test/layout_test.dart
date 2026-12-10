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
      temperature: -35.4,
      apparentTemperature: -42.8,
      humidity: 100,
      weatherCode: 71,
      isDay: true,
      precipitation: 12.4,
      windSpeed: 125,
      windGusts: 189,
      windDirection: 315,
      pressure: 1045,
      cloudCover: 100,
      visibility: 400,
      dewPoint: -38.2,
    ),
    hourly: List.generate(
      48,
      (i) => HourlyPoint(
        time: base.add(Duration(hours: i)),
        temperature: 42.0 - i,
        weatherCode: i.isEven ? 3 : 95,
        precipitationProbability: 100,
        isDay: i < 5,
      ),
    ),
    daily: List.generate(
      7,
      (i) => DailyPoint(
        date: DateTime(2026, 12, 9).add(Duration(days: i)),
        weatherCode: 95,
        maxTemperature: 12.3 + i,
        minTemperature: -18.7 + i,
        sunrise: DateTime(2026, 12, 9, 4, 5),
        sunset: DateTime(2026, 12, 9, 21, 55),
        uvIndexMax: 12.4,
        precipitationProbabilityMax: 100,
        precipitationSum: 28.4,
        windSpeedMax: 145,
      ),
    ),
    airQuality: const AirQuality(
      pm25: 123.4,
      pm10: 234.5,
      europeanAqi: 100,
      usAqi: 190,
    ),
    fetchedAt: DateTime.now(),
    utcOffsetSeconds: 0,
  );
}

Future<AppController> _pumpApp(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final controller = AppController(api: _FakeApi());
  await tester.pumpWidget(WeatherApp(controller: controller));
  await controller.init();
  await tester.pumpAndSettle();
  return controller;
}

Future<void> _dispose(WidgetTester tester, AppController controller) async {
  await tester.pumpWidget(const SizedBox.shrink());
  controller.dispose();
}

void _expectNoError(WidgetTester tester, {String size = ''}) {
  final error = tester.takeException();
  if (error == null) return;
  debugPrint('LAYOUT ERROR at $size: $error');
  if (error is FlutterError) {
    debugPrint(error.toStringDeep());
  }
  fail('Layout broke at $size: $error');
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const sizes = <String, Size>{
    'small phone 320x640': Size(320, 640),
    'phone 360x740': Size(360, 740),
    'large phone 430x932': Size(430, 932),
    'tablet 800x1000': Size(800, 1000),
    'desktop 1280x900': Size(1280, 900),
  };

  for (final entry in sizes.entries) {
    testWidgets('home screen fits at ${entry.key}', (tester) async {
      final controller = await _pumpApp(tester, entry.value);
      _expectNoError(tester);

      await tester.drag(
          find.byType(CustomScrollView).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      _expectNoError(tester);

      await _dispose(tester, controller);
    });
  }

  testWidgets('home screen fits with large text at 320 width', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final controller = await _pumpApp(tester, const Size(320, 640));
    _expectNoError(tester, size: '320x640 large text');

    await tester.drag(
        find.byType(CustomScrollView).first, const Offset(0, -3000));
    await tester.pumpAndSettle();
    _expectNoError(tester, size: '320x640 large text scrolled');

    await _dispose(tester, controller);
  });

  testWidgets('detail cards have the same height', (tester) async {
    final controller = await _pumpApp(tester, const Size(430, 932));
    await tester.drag(
        find.byType(CustomScrollView).first, const Offset(0, -1600));
    await tester.pumpAndSettle();
    final cards = find.byKey(const Key('detail_card'));
    expect(cards, findsWidgets);
    final heights = tester
        .elementList(cards)
        .map((element) => (element.renderObject! as RenderBox).size.height)
        .toList();
    for (final height in heights) {
      expect(height, closeTo(heights.first, 0.5));
    }

    await _dispose(tester, controller);
  });

  testWidgets('tapping a detail card explains it', (tester) async {
    final controller = await _pumpApp(tester, const Size(430, 932));
    await tester.drag(
        find.byType(CustomScrollView).first, const Offset(0, -1600));
    await tester.pumpAndSettle();

    final card = find.byKey(const Key('detail_card')).first;
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.textContaining('temperature you feel'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.textContaining('temperature you feel'), findsNothing);

    await _dispose(tester, controller);
  });

  testWidgets('settings screen fits at 320 width', (tester) async {
    final controller = await _pumpApp(tester, const Size(320, 640));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await _dispose(tester, controller);
  });

  testWidgets('search screen fits at 320 width', (tester) async {
    final controller = await _pumpApp(tester, const Size(320, 640));
    await tester.tap(find.byTooltip('Search a city'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await _dispose(tester, controller);
  });
}
