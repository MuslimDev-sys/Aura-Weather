import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_strings.dart';

IconData weatherIcon(int code, {bool isDay = true}) {
  if (code == 0) return isDay ? Icons.wb_sunny : Icons.nightlight_round;
  if (code == 1) return isDay ? Icons.wb_sunny : Icons.nights_stay;
  if (code == 2) return isDay ? Icons.wb_cloudy : Icons.nights_stay;
  if (code == 3) return Icons.cloud;
  if (code == 45 || code == 48) return Icons.blur_on;
  if (code >= 51 && code <= 57) return Icons.grain;
  if (code >= 61 && code <= 67) return Icons.water_drop;
  if (code >= 71 && code <= 77) return Icons.ac_unit;
  if (code == 80 || code == 81 || code == 82) return Icons.umbrella;
  if (code == 85 || code == 86) return Icons.ac_unit;
  if (code >= 95) return Icons.bolt;
  return Icons.wb_cloudy;
}

bool isRainCode(int code) =>
    (code >= 51 && code <= 67) || (code >= 80 && code <= 82) || code >= 95;

bool isSnowCode(int code) => code >= 71 && code <= 86;

/// The weather background, built from the Material 3 color scheme so a new
/// theme color changes the main page too.
List<Color> weatherGradient(
  int code, {
  required bool isDay,
  required ColorScheme scheme,
}) {
  final primary = scheme.primary;
  final isLight = scheme.brightness == Brightness.light;

  if (isLight) {
    final base = scheme.primaryContainer;
    Color mix(Color color, double amount) =>
        Color.lerp(base, color, amount)!;
    if (isSnowCode(code)) {
      return [
        mix(const Color(0xFFF4F8FC), 0.82),
        mix(const Color(0xFFC6DAEC), 0.5),
      ];
    }
    if (code >= 95) {
      return [
        mix(const Color(0xFFE2DDEE), 0.7),
        mix(const Color(0xFFB3A9C9), 0.42),
      ];
    }
    if (isRainCode(code) || code == 45 || code == 48) {
      return [
        mix(const Color(0xFFDCE6EE), 0.68),
        mix(const Color(0xFFAFBFCE), 0.4),
      ];
    }
    if (!isDay) {
      return [
        mix(const Color(0xFFDCE3F2), 0.65),
        Color.lerp(const Color(0xFFB6C2DA), primary, 0.30)!,
      ];
    }
    if (code == 0 || code == 1) {
      return [
        mix(Colors.white, 0.45),
        Color.lerp(base, primary, 0.30)!,
      ];
    }
    return [
      mix(const Color(0xFFE6EDF3), 0.55),
      Color.lerp(const Color(0xFFC3D0DB), base, 0.5)!,
    ];
  }

  Color darken(Color base, double amount) =>
      Color.lerp(base, primary, amount)!;

  if (isSnowCode(code)) {
    return [darken(const Color(0xFF5C7A99), 0.3), darken(const Color(0xFF243B53), 0.4)];
  }
  if (code >= 95) {
    return [darken(const Color(0xFF4B3F72), 0.35), darken(const Color(0xFF141325), 0.3)];
  }
  if (isRainCode(code) || code == 45 || code == 48) {
    return [darken(const Color(0xFF3A6073), 0.35), darken(const Color(0xFF16222A), 0.35)];
  }
  if (!isDay) {
    return [
      Color.lerp(scheme.surface, primary, 0.30)!,
      Color.lerp(scheme.surface, Colors.black, 0.55)!,
    ];
  }
  if (code == 0 || code == 1) {
    return [
      Color.lerp(primary, scheme.surface, 0.55)!,
      Color.lerp(primary, Colors.black, 0.72)!,
    ];
  }
  return [darken(const Color(0xFF4E7CA8), 0.35), darken(const Color(0xFF20364F), 0.4)];
}

Color uvColor(double uv) {
  if (uv < 3) return const Color(0xFF4CAF50);
  if (uv < 6) return const Color(0xFFFFC107);
  if (uv < 8) return const Color(0xFFFF9800);
  if (uv < 11) return const Color(0xFFF44336);
  return const Color(0xFF9C27B0);
}

Color aqiColor(int aqi) {
  if (aqi <= 20) return const Color(0xFF4CAF50);
  if (aqi <= 40) return const Color(0xFF8BC34A);
  if (aqi <= 60) return const Color(0xFFFFC107);
  if (aqi <= 80) return const Color(0xFFFF9800);
  if (aqi <= 100) return const Color(0xFFF44336);
  return const Color(0xFF7B1FA2);
}

String weekdayShort(DateTime date, String locale) =>
    DateFormat('EEE', locale).format(date);

String weekdayLong(DateTime date, String locale) =>
    DateFormat('EEEE', locale).format(date);

String dayLabel(DateTime date, DateTime now, AppStrings s) {
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return s.today;
  if (diff == 1) return s.tomorrow;
  return weekdayLong(date, s.locale.languageCode);
}

String hourLabel(DateTime time,
        {bool use24Hour = true, String locale = 'en'}) =>
    DateFormat(use24Hour ? 'HH:mm' : 'h:mm a', locale).format(time);

String clockLabel(DateTime time,
        {bool use24Hour = true, String locale = 'en'}) =>
    DateFormat(use24Hour ? 'HH:mm' : 'h:mm a', locale).format(time);

String monthDayLabel(DateTime date, {String locale = 'en'}) =>
    DateFormat('d MMM', locale).format(date);
