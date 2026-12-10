import 'app_strings.dart';

/// The text of the app in English.
class AppStringsEn extends AppStrings {
  const AppStringsEn(super.locale);

  // General.
  @override
  String get appName => 'Aura Weather';
  @override
  String get settings => 'Settings';
  @override
  String get cancel => 'Cancel';
  @override
  String get clear => 'Clear';
  @override
  String get clearShort => 'Clear';
  @override
  String get tryAgain => 'Try again';
  @override
  String get gotIt => 'Got it';
  @override
  String get retry => 'Retry';
  @override
  String get undo => 'Undo';
  @override
  String get day => 'Day';
  @override
  String get night => 'Night';
  @override
  String get now => 'Now';
  @override
  String get today => 'Today';
  @override
  String get tomorrow => 'Tomorrow';
  @override
  String get unitsShortKm => 'km';
  @override
  String get unitsShortMm => 'mm';
  @override
  String get uviShort => 'UV';

  // Home.
  @override
  String get searchCity => 'Search a city';
  @override
  String get useMyLocation => 'Use my location';
  @override
  String get savedCities => 'Saved cities';
  @override
  String get currentLocation => 'Current location';
  @override
  String get weather => 'Weather';
  @override
  String get noWeatherData => 'No weather data yet';
  @override
  String get checkConnection =>
      'Check your internet connection and try again.';
  @override
  String get showingSavedData => 'Showing saved data';
  @override
  String get savedData => 'Saved data';
  @override
  String get savedForecastNote =>
      'This is the last forecast that was saved on this device.';
  @override
  String updatedLabel(String date, String time) =>
      'Updated $date, $time · Open-Meteo';
  @override
  String get tapForExplanation => 'Tap for an explanation';

  // Weather values.
  @override
  String get feelsLike => 'Feels like';
  @override
  String highLow(int high, int low) => 'High $high° · Low $low°';
  @override
  String get humidity => 'Humidity';
  @override
  String get wind => 'Wind';
  @override
  String get pressure => 'Pressure';
  @override
  String get uvIndex => 'UV index';
  @override
  String get cloudCover => 'Cloud cover';
  @override
  String get visibility => 'Visibility';
  @override
  String get dewPoint => 'Dew point';
  @override
  String get rainNow => 'Rain now';
  @override
  String get sunrise => 'Sunrise';
  @override
  String get sunset => 'Sunset';
  @override
  String get daylight => 'Daylight';
  @override
  String get gusts => 'gusts';
  @override
  String get next24Hours => 'Next 24 hours';
  @override
  String get sevenDay => '7-day forecast';
  @override
  String get weatherDetails => 'Weather details';
  @override
  String get airQuality => 'Air quality';
  @override
  String get sun => 'Sun';
  @override
  String get europeanAqi => 'European AQI';
  @override
  String get usAqiLabel => 'US AQI';
  @override
  String usAqi(int value) => 'US AQI $value';
  @override
  String windChip(String speed) => 'Wind $speed';
  @override
  String daylightValue(String duration) => 'Daylight $duration';
  @override
  String hourShort(int hours) => '${hours}h';
  @override
  String minuteShort(int minutes) => '${minutes}m';

  @override
  String weatherDescription(int code) {
    if (code == 0) return 'Clear sky';
    if (code == 1) return 'Mainly clear';
    if (code == 2) return 'Partly cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Fog';
    if (code == 51) return 'Light drizzle';
    if (code == 53) return 'Drizzle';
    if (code == 55) return 'Heavy drizzle';
    if (code == 56 || code == 57) return 'Freezing drizzle';
    if (code == 61) return 'Light rain';
    if (code == 63) return 'Rain';
    if (code == 65) return 'Heavy rain';
    if (code == 66 || code == 67) return 'Freezing rain';
    if (code == 71) return 'Light snow';
    if (code == 73) return 'Snow';
    if (code == 75) return 'Heavy snow';
    if (code == 77) return 'Snow grains';
    if (code == 80) return 'Light rain showers';
    if (code == 81) return 'Rain showers';
    if (code == 82) return 'Heavy rain showers';
    if (code == 85) return 'Light snow showers';
    if (code == 86) return 'Snow showers';
    if (code == 95) return 'Thunderstorm';
    if (code == 96 || code == 99) return 'Thunderstorm with hail';
    return 'Unknown weather';
  }

  @override
  String uvLabel(double uv) {
    if (uv < 3) return 'Low';
    if (uv < 6) return 'Moderate';
    if (uv < 8) return 'High';
    if (uv < 11) return 'Very high';
    return 'Extreme';
  }

  @override
  String aqiLabel(int aqi) {
    if (aqi <= 20) return 'Good';
    if (aqi <= 40) return 'Fair';
    if (aqi <= 60) return 'Moderate';
    if (aqi <= 80) return 'Poor';
    if (aqi <= 100) return 'Very poor';
    return 'Extremely poor';
  }

  @override
  String humidityLabel(int humidity) {
    if (humidity < 30) return 'Dry';
    if (humidity < 60) return 'Comfortable';
    if (humidity < 80) return 'Humid';
    return 'Very humid';
  }

  @override
  String windDirection(double degrees) {
    const names = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return names[(((degrees % 360) / 45).round()) % 8];
  }

  // Settings.
  @override
  String get themeMode => 'Theme mode';
  @override
  String get system => 'System';
  @override
  String get light => 'Light';
  @override
  String get dark => 'Dark';
  @override
  String get themeColor => 'Theme color';
  @override
  String get units => 'Units';
  @override
  String get temperatureUnit => 'Temperature unit';
  @override
  String get windSpeedUnit => 'Wind speed unit';
  @override
  String get timeFormat => 'Time format';
  @override
  String get hour24 => '24-hour';
  @override
  String get hour12 => '12-hour';
  @override
  String refreshLabel(int minutes) =>
      minutes >= 60 ? '${minutes ~/ 60}h' : '${minutes}m';
  @override
  String get updates => 'Updates';
  @override
  String get off => 'Off';
  @override
  String get autoRefresh => 'Automatic refresh while the app is open';
  @override
  String get data => 'Data';
  @override
  String get refreshNow => 'Refresh now';
  @override
  String get getNewestForecast => 'Get the newest forecast';
  @override
  String get weatherData => 'Weather data';
  @override
  String get dataSourceDescription =>
      'Open-Meteo forecast, air quality and city search';
  @override
  String get clearSavedCities => 'Clear saved cities and cache';
  @override
  String get about => 'About';
  @override
  String get weatherApp => 'Weather app';
  @override
  String get aboutDescription =>
      'Built with Flutter and Material 3. Pull down to refresh.';
  @override
  String get clearAllTitle => 'Clear all data?';
  @override
  String get clearAllBody =>
      'This removes all saved cities and the saved forecast. '
      'The app starts again with the default city.';
  @override
  String get weatherUpToDate => 'Weather is up to date.';
  @override
  String get language => 'Language';
  @override
  String get systemLanguage => 'System language';

  @override
  String themeSeedName(String name) {
    switch (name) {
      case 'blue':
        return 'Blue';
      case 'teal':
        return 'Teal';
      case 'green':
        return 'Green';
      case 'purple':
        return 'Purple';
      case 'orange':
        return 'Orange';
    }
    return name;
  }

  @override
  String seedThemeColor(String seed) => '$seed theme color';

  @override
  String unitLabel(String name) {
    switch (name) {
      case 'kmh':
        return 'km/h';
      case 'mph':
        return 'mph';
      case 'ms':
        return 'm/s';
    }
    return name;
  }

  @override
  String removePlace(String name) => 'Remove $name';

  @override
  String placeRemoved(String name) => '$name removed';

  @override
  String helpTooltip(String title) => 'What $title means';

  // Search.
  @override
  String get cityNameHint => 'City name, for example Tokyo';
  @override
  String get useCurrentLocation => 'Use my current location';
  @override
  String get findWeatherHere => 'Find the weather where you are now';
  @override
  String get noCityFound => 'No city found. Try another name.';
  @override
  String get typeToSearch => 'Type at least one letter to search.';
  @override
  String get addCity => 'Add city';
  @override
  String get addACity => 'Add a city';
  @override
  String get noSavedCities => 'No saved cities';
  @override
  String get findACity => 'Find a city';

  @override
  String errorText(String? code) {
    if (code == null || code.isEmpty) return '';
    if (code.startsWith('error:http:')) {
      final status = code.substring('error:http:'.length);
      return 'The weather service answered with code $status.';
    }
    switch (code) {
      case 'error:timeout':
        return 'The weather service took too long to answer.';
      case 'error:network':
        return 'I cannot reach the weather service. '
            'Check your internet connection.';
      case 'error:location-off':
        return 'Location service is off. Turn it on and try again.';
      case 'error:location-blocked':
        return 'Location permission is blocked. '
            'Allow it in the app settings.';
      case 'error:location-failed':
        return 'I cannot get your location now.';
    }
    return code;
  }

  // Card explanations.
  @override
  ({String title, String summary, List<String> points}) get feelsLikeHelp => (
        title: feelsLike,
        summary: 'This is the temperature you feel on your skin. '
            'It uses wind and humidity, not only the air temperature.',
        points: const [
          'A strong wind makes cold air feel colder.',
          'High humidity makes hot air feel hotter.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get humidityHelp => (
        title: humidity,
        summary: 'This is how much water vapour is in the air, '
            'as a percent of the maximum the air can hold.',
        points: const [
          'Below 30% feels dry.',
          '30% to 60% feels comfortable.',
          'Above 80% feels very humid.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get windHelp => (
        title: wind,
        summary: 'Wind speed near the ground, and the direction the wind '
            'comes from. "Gusts" are short, faster bursts of wind.',
        points: const [
          'North wind means the wind comes from the north.',
          'A gust is often 50% stronger than the average wind.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get pressureHelp => (
        title: pressure,
        summary: 'Air pressure at sea level, in hectopascal (hPa). '
            'It shows the weight of the air above you.',
        points: const [
          'High pressure, above about 1015 hPa, usually brings clear '
              'and calm weather.',
          'Low pressure often brings clouds, wind and rain.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get uvHelp => (
        title: uvIndex,
        summary: 'This is the strength of the sun’s UV rays at the '
            'sunniest hour of the day.',
        points: const [
          '0 to 2 is low.',
          '3 to 5 is moderate: use sun protection.',
          '6 to 7 is high.',
          '8 and above is very high to extreme.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get cloudCoverHelp =>
      (
        title: cloudCover,
        summary: 'This is how much of the sky is covered by clouds, in percent.',
        points: const [
          '0% means a clear sky.',
          '100% means the sky is fully covered.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get visibilityHelp =>
      (
        title: visibility,
        summary: 'This is how far you can see clearly. '
            'Fog, heavy rain and snow reduce it.',
        points: const [
          'Below 5 km is hazy.',
          'Below 1 km is fog.',
          'Below 200 m is dangerous for driving.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get dewPointHelp => (
        title: dewPoint,
        summary: 'This is the temperature at which the air is full of '
            'water vapour. If the air cools more, water drops form.',
        points: const [
          'When the dew point is close to the air temperature, you can see '
              'fog, mist or dew.',
          'A high dew point feels sticky.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get rainHelp => (
        title: rainNow,
        summary: 'This is how much rain fell in the last hour, '
            'in millimetres (mm).',
        points: const [
          '1 mm is about one litre of water on each square metre.',
          'More than 10 mm in one hour is heavy rain.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get sunriseHelp => (
        title: sunrise,
        summary: 'The times the sun comes up and goes down today. '
            'Daylight is the time between them.',
        points: const ['The times use the local time of the city you look at.'],
      );

  @override
  ({String title, String summary, List<String> points}) get detailsHelp => (
        title: weatherDetails,
        summary: 'Ten cards with facts about the weather right now '
            'in this city.',
        points: const [
          'Tap any card to read what it means.',
          'The values come from the Open-Meteo weather model.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get hourlyHelp => (
        title: next24Hours,
        summary: 'The forecast for the next 24 hours. '
            'The line shows the temperature.',
        points: const [
          'Each hour shows the expected weather icon and temperature.',
          'A blue number is the chance of rain in that hour.',
          'Swipe or scroll the hours to see more.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get dailyHelp => (
        title: sevenDay,
        summary: 'The expected weather for the next seven days. '
            'The bar shows the low and high temperature for each day.',
        points: const [
          'The number next to each day is the chance of rain.',
          'Tap a day to see the UV index, wind, rain amount and sun times.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get airQualityHelp =>
      (
        title: airQuality,
        summary: 'The European Air Quality Index shows how clean the air is. '
            'Lower is better.',
        points: const [
          '0 to 20 is good.',
          '21 to 40 is fair.',
          '41 to 60 is moderate.',
          'Above 80 is poor to extremely poor.',
          'PM2.5 and PM10 are tiny dust particles. They can hurt your lungs.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get sunHelp => (
        title: sun,
        summary: 'Sunrise, sunset and the number of daylight hours today.',
        points: const [
          'The bar shows how much of the daylight has passed.',
          'UV rays are strongest near midday.',
        ],
      );
}
