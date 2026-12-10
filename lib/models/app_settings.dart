import 'package:flutter/material.dart';

enum AppSeed {
  blue(Color(0xFF1B6FD8)),
  teal(Color(0xFF00796B)),
  green(Color(0xFF2E7D32)),
  purple(Color(0xFF6A3EC4)),
  orange(Color(0xFFD9661F));

  const AppSeed(this.color);

  final Color color;

  static AppSeed fromName(String? name) {
    return AppSeed.values.firstWhere(
      (seed) => seed.name == name,
      orElse: () => AppSeed.blue,
    );
  }
}

enum WindUnit {
  kmh,
  mph,
  ms;

  static WindUnit fromName(String? name) {
    return WindUnit.values.firstWhere(
      (unit) => unit.name == name,
      orElse: () => WindUnit.kmh,
    );
  }
}
