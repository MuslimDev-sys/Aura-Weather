import 'package:flutter/material.dart';

import 'app_strings_ar.dart';
import 'app_strings_en.dart';

/// The text of the app.
///
/// Each language has its own file: `app_strings_en.dart` for English and
/// `app_strings_ar.dart` for Arabic. This class lists the text that the
/// screens use, and picks the file for the current locale.
abstract class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  /// The text for [locale].
  factory AppStrings.ofLocale(Locale locale) => locale.languageCode == 'ar'
      ? AppStringsAr(locale)
      : AppStringsEn(locale);

  /// True for Arabic. Used for layout, such as letter spacing and charts.
  bool get isArabic => locale.languageCode == 'ar';

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings)!;

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  static const List<Locale> supportedLocales = [Locale('en'), Locale('ar')];

  static String languageName(String code) {
    switch (code) {
      case 'ar':
        return 'العربية';
      case 'en':
        return 'English';
      default:
        return '';
    }
  }

  // General.
  String get appName;
  String get settings;
  String get cancel;
  String get clear;
  String get clearShort;
  String get tryAgain;
  String get gotIt;
  String get retry;
  String get undo;
  String get day;
  String get night;
  String get now;
  String get today;
  String get tomorrow;
  String get unitsShortKm;
  String get unitsShortMm;
  String get uviShort;

  // Home.
  String get searchCity;
  String get useMyLocation;
  String get savedCities;
  String get currentLocation;
  String get weather;
  String get noWeatherData;
  String get checkConnection;
  String get showingSavedData;
  String get savedData;
  String get savedForecastNote;
  String updatedLabel(String date, String time);
  String get tapForExplanation;

  // Weather values.
  String get feelsLike;
  String highLow(int high, int low);
  String get humidity;
  String get wind;
  String get pressure;
  String get uvIndex;
  String get cloudCover;
  String get visibility;
  String get dewPoint;
  String get rainNow;
  String get sunrise;
  String get sunset;
  String get daylight;
  String get gusts;
  String get next24Hours;
  String get sevenDay;
  String get weatherDetails;
  String get airQuality;
  String get sun;
  String get europeanAqi;
  String get usAqiLabel;
  String aqiDescriptor(String label) => '$label · $europeanAqi';
  String usAqi(int value);
  String uvChip(String value, String label) => 'UV $value · $label';
  String windChip(String speed);
  String daylightValue(String duration);
  String hourShort(int hours);
  String minuteShort(int minutes);
  String weatherDescription(int code);
  String uvLabel(double uv);
  String aqiLabel(int aqi);
  String humidityLabel(int humidity);
  String windDirection(double degrees);

  // Settings.
  String get themeMode;
  String get system;
  String get light;
  String get dark;
  String get themeColor;
  String get units;
  String get temperatureUnit;
  String get windSpeedUnit;
  String get timeFormat;
  String get hour24;
  String get hour12;
  String refreshLabel(int minutes);
  String get updates;
  String get off;
  String get autoRefresh;
  String get data;
  String get refreshNow;
  String get getNewestForecast;
  String get weatherData;
  String get dataSourceDescription;
  String get clearSavedCities;
  String get about;
  String get weatherApp;
  String get aboutDescription;
  String get clearAllTitle;
  String get clearAllBody;
  String get weatherUpToDate;
  String get language;
  String get systemLanguage;
  String themeSeedName(String name);
  String seedThemeColor(String seed);
  String unitLabel(String name);

  /// The city name, with a local name when the geocoder has none.
  String placeName(String name, {bool isCurrentLocation = false}) {
    if (name.trim().isNotEmpty) return name;
    return isCurrentLocation ? currentLocation : weather;
  }

  String removePlace(String name);
  String placeRemoved(String name);
  String helpTooltip(String title);

  // Search.
  String get cityNameHint;
  String get useCurrentLocation;
  String get findWeatherHere;
  String get noCityFound;
  String get typeToSearch;
  String get addCity;
  String get addACity;
  String get noSavedCities;
  String get findACity;

  /// Shows an error code from the data layer in the current language.
  String errorText(String? code);

  // Card explanations.
  ({String title, String summary, List<String> points}) get feelsLikeHelp;
  ({String title, String summary, List<String> points}) get humidityHelp;
  ({String title, String summary, List<String> points}) get windHelp;
  ({String title, String summary, List<String> points}) get pressureHelp;
  ({String title, String summary, List<String> points}) get uvHelp;
  ({String title, String summary, List<String> points}) get cloudCoverHelp;
  ({String title, String summary, List<String> points}) get visibilityHelp;
  ({String title, String summary, List<String> points}) get dewPointHelp;
  ({String title, String summary, List<String> points}) get rainHelp;
  ({String title, String summary, List<String> points}) get sunriseHelp;
  ({String title, String summary, List<String> points}) get detailsHelp;
  ({String title, String summary, List<String> points}) get hourlyHelp;
  ({String title, String summary, List<String> points}) get dailyHelp;
  ({String title, String summary, List<String> points}) get airQualityHelp;
  ({String title, String summary, List<String> points}) get sunHelp;
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppStrings.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) async => AppStrings.ofLocale(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppStrings> old) => false;
}
