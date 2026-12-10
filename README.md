# Aura Weather

Aura Weather is a weather app for Android, iOS, the web, Linux, Windows and
macOS. It is built with Flutter and Material 3. It shows live forecasts, hourly
and daily charts, air quality and sun times. You can save cities and read every
card in English or Arabic.

<p align="center">
  <img src="docs/screenshot-light.png" alt="Aura Weather in light mode" width="300">
  <img src="docs/screenshot-dark.png" alt="Aura Weather in dark mode" width="300">
</p>

## Screenshots

| Light | Dark | Arabic (right to left) | Arabic dark |
|---|---|---|---|
| ![Light mode](docs/screenshot-light.png) | ![Dark mode](docs/screenshot-dark.png) | ![Arabic](docs/screenshot-ar.png) | ![Arabic dark](docs/screenshot-ar-dark.png) |

## Features

- **Current conditions**: temperature, feels-like, today's high and low, a day
  or night icon and the local time of the city.
- **Next 24 hours**: a temperature line chart and hourly tiles with weather
  icons, temperatures and the chance of rain.
- **7-day forecast**: daily low and high with a range bar. Tap a day to see the
  UV index, wind, rain amount and sun times.
- **Weather details**: feels-like, humidity, wind and gusts, pressure, UV index,
  cloud cover, visibility, dew point, rain, sunrise and sunset.
- **Air quality**: European AQI with a colour scale, PM2.5, PM10 and the US AQI.
- **Sun card**: sunrise, sunset, daylight length and a daylight progress bar.
- **City search** with live results and **saved cities** with remove and undo.
- **Current location** with Android and iOS location permission handling.
- **Themes**: system, light and dark, plus five Material 3 seed colours (blue,
  teal, green, purple, orange).
- **Languages**: English and Arabic, with system default. Arabic turns the whole
  app right to left, including cards, charts, dates, times and weather text.
  City and country names also follow the app language.
- **Units**: °C or °F, wind in km/h, mph or m/s, 12-hour or 24-hour time.
- **Updates**: pull to refresh, a manual refresh button, and an automatic refresh
  every 10 minutes, 30 minutes, 1 hour or off.
- **Offline**: the last forecast is saved on the device and shown when the
  network fails.
- **Help on demand**: tap a card or its info button to read what the value means.
- **Responsive layout** from 320 px phone screens to desktop, including large
  system text.

## Download

The [Releases](https://github.com/MuslimDev-sys/Aura-Weather/releases) page has
the latest build for each platform:

- `aura-weather-android.apk` for Android
- `aura-weather-android.aab` for Google Play
- `aura-weather-web.zip` for the web
- `aura-weather-linux.tar.gz` for Linux
- `aura-weather-windows.zip` for Windows
- `aura-weather-macos.zip` for macOS

The macOS, Windows and Linux builds are not signed, so the system may ask for
confirmation the first time you open them. The Android APK is signed with a
debug key, so it is for testing only. The web build runs from any static file
server. To start it from the zip:

```bash
unzip aura-weather-web.zip -d aura-weather-web
cd aura-weather-web && python -m http.server 8080
```

Then open http://localhost:8080.

## Build from source

You need Flutter 3.41 or newer with Dart 3.11 or newer.

```bash
flutter pub get
flutter run
```

The app opens with London. Use the search button to add another city, or the
location button to use your current position.

Release builds:

```bash
flutter build apk --release        # Android APK
flutter build appbundle --release  # Android App Bundle
flutter build web --release        # Web, output in build/web
flutter build linux --release      # Linux
flutter build windows --release    # Windows
flutter build macos --release      # macOS
flutter build ios --release        # iOS, needs macOS and Xcode
```

### Platform notes

- **Android and iOS**: the app asks for location permission only when you tap
  "Use my location". Internet access is needed for the forecast.
- **Web**: the browser asks for location permission when you tap the location
  button.
- **Windows**: the desktop build needs Windows Developer Mode for plugin
  symlinks.
- **Linux**: install `libgtk-3-dev` and `ninja-build` before the first build.

## Project layout

```
lib/
├── l10n/                           Text, one file for each language
├── models/                         Places, weather data and settings
├── screens/                        Home, search, saved cities and settings
├── services/                       Weather API and local storage
├── state/app_controller.dart       App state, units, theme and settings
├── theme/                          Material 3 theme and colour palette
├── utils/weather_visuals.dart      Weather text, icons and gradients
├── widgets/                        Cards, charts and the help sheet
└── main.dart
android/, ios/, web/                Phone and web runners
linux/, macos/, windows/            Desktop runners
assets/icon/                        Icon source and generator script
docs/                               Screenshots
test/                               Unit and layout tests
```

## How it works

The app follows MVVM with a small data layer:

| Layer | Folder | Job |
|---|---|---|
| Model | `lib/models/` | Data classes such as `Place`, `WeatherBundle` and the app settings |
| Data | `lib/services/` | `WeatherApi` for the network, `Storage` for local data |
| View model | `lib/state/app_controller.dart` | Holds state, loads data, handles units, theme and settings |
| View | `lib/screens/`, `lib/widgets/` | Screens and widgets, with no network code |
| Theme | `lib/theme/` | Material 3 themes and the weather colour palette |
| Text | `lib/l10n/` | One text file for each language |
| Helpers | `lib/utils/` | Weather icons, gradients, dates and units |

`AppController` is a `ChangeNotifier`. `AppScope`, an `InheritedNotifier`,
shares it with every screen. The data layer returns error codes, and the UI
turns them into text in the current language.

## Languages

All user-facing text lives in `lib/l10n/`:

- `app_strings.dart` is the shared base class. It lists the text the screens use
  and picks the file for the current locale.
- `app_strings_en.dart` holds the English text.
- `app_strings_ar.dart` holds the Arabic text.

Each file holds the screen text, card help, weather descriptions, units and
error messages of its language. The screens have no hardcoded text.

To add a language, copy one language file, change its text, add the class to
`AppStrings.ofLocale`, then add the locale to `supportedLocales`. Flutter
switches the layout to right to left on its own for right-to-left languages.

## Data and limits

- Forecasts, air quality and city search come from
  [Open-Meteo](https://open-meteo.com) and need no API key.
- Reverse geocoding (coordinates to a city name) comes from
  [BigDataCloud](https://www.bigdatacloud.com).
- The forecast updates at the source about every 15 minutes. The app refreshes
  on the schedule you choose.
- Air quality is a separate service. If it is not available, the air quality
  card is hidden.
- The app keeps the last forecast for each saved city and shows it, with a note,
  when the network fails.
- The app has no account and sends no personal data to a server of its own.

## Tests

```bash
flutter analyze
flutter test
```

The tests cover the data models and JSON round trips, the weather labels in
English and Arabic, units, AQI levels and the layout. The layout tests render
the home screen at 320×640, 360×740, 430×932, 800×1000 and 1280×900 with 130%
text, and check the settings and search screens for overflow. The RTL tests open
the Arabic app and check the right-to-left direction and the small phone layout.

## Continuous integration

`.github/workflows/ci.yml` runs on every push to `main` and on every pull
request. It installs the packages, runs `flutter analyze`, runs `flutter test`
and builds the web app. The web build is kept as a workflow artifact.

## Releases

`.github/workflows/release.yml` runs when you push a tag such as `v1.0.0`. It
runs the checks, then builds the Android APK and AAB, the web app, and the
Linux, Windows and macOS apps. When the builds pass, it publishes a GitHub
release with the files listed in [Download](#download).

```bash
git tag v1.0.0
git push origin v1.0.0
```

You can also start the workflow from the Actions tab. A run without a tag builds
every platform and saves the files as artifacts, but it does not publish a
release.

## App name and icon

The name is set in the Android manifest, the iOS `Info.plist`, the desktop
runners and the web `manifest.json` and `index.html`. The icon is drawn by
`assets/icon/make_icons.py`. After you change that script or the source image,
run:

```bash
python assets/icon/make_icons.py
dart run flutter_launcher_icons
```

## Credits

- Weather, air quality and city search data by
  [Open-Meteo](https://open-meteo.com).
- Reverse geocoding by [BigDataCloud](https://www.bigdatacloud.com).
- Icons from Material Symbols.
- Built with [Flutter](https://flutter.dev) and
  [Material 3](https://m3.material.io).

## License

MIT. See [LICENSE](LICENSE).
