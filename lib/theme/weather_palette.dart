import 'package:flutter/material.dart';

/// Text and card colors that sit on the weather background. All colors come
/// from the Material 3 [ColorScheme], so a new theme color changes them too.
@immutable
class WeatherPalette extends ThemeExtension<WeatherPalette> {
  const WeatherPalette({
    required this.foreground,
    required this.muted,
    required this.card,
    required this.border,
    required this.precipitation,
    required this.icon,
    required this.isLight,
  });

  final Color foreground;
  final Color muted;
  final Color card;
  final Color border;
  final Color precipitation;

  /// One color for every weather and card icon.
  final Color icon;
  final bool isLight;

  factory WeatherPalette.fromScheme(ColorScheme scheme) {
    final isLight = scheme.brightness == Brightness.light;
    return WeatherPalette(
      foreground: scheme.onSurface,
      muted: scheme.onSurfaceVariant,
      card: isLight
          ? scheme.surface.withValues(alpha: 0.62)
          : scheme.surfaceContainerHigh.withValues(alpha: 0.55),
      border: scheme.outlineVariant.withValues(alpha: isLight ? 0.6 : 0.45),
      precipitation: scheme.primary,
      icon: scheme.onSurfaceVariant,
      isLight: isLight,
    );
  }

  static WeatherPalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<WeatherPalette>() ??
        WeatherPalette.fromScheme(theme.colorScheme);
  }

  @override
  WeatherPalette copyWith({
    Color? foreground,
    Color? muted,
    Color? card,
    Color? border,
    Color? precipitation,
    Color? icon,
    bool? isLight,
  }) {
    return WeatherPalette(
      foreground: foreground ?? this.foreground,
      muted: muted ?? this.muted,
      card: card ?? this.card,
      border: border ?? this.border,
      precipitation: precipitation ?? this.precipitation,
      icon: icon ?? this.icon,
      isLight: isLight ?? this.isLight,
    );
  }

  @override
  WeatherPalette lerp(ThemeExtension<WeatherPalette>? other, double t) {
    if (other is! WeatherPalette) return this;
    return WeatherPalette(
      foreground: Color.lerp(foreground, other.foreground, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      card: Color.lerp(card, other.card, t)!,
      border: Color.lerp(border, other.border, t)!,
      precipitation: Color.lerp(precipitation, other.precipitation, t)!,
      icon: Color.lerp(icon, other.icon, t)!,
      isLight: t < 0.5 ? isLight : other.isLight,
    );
  }
}
