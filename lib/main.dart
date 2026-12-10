import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_strings.dart';
import 'screens/home_screen.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  runApp(WeatherApp(controller: controller));
  controller.init();
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return AppScope(
          controller: controller,
          child: MaterialApp(
            onGenerateTitle: (context) => AppStrings.of(context).appName,
            debugShowCheckedModeBanner: false,
            locale: controller.locale,
            supportedLocales: AppStrings.supportedLocales,
            localizationsDelegates: const [
              AppStrings.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light(controller.seedColor),
            darkTheme: AppTheme.dark(controller.seedColor),
            themeMode: controller.themeMode,
            home: const HomeScreen(),
          ),
        );
      },
    );
  }
}
