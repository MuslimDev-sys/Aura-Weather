import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/app_settings.dart';
import '../state/app_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _SectionLabel(s.language),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'system',
                label: Text(s.systemLanguage),
                icon: const Icon(Icons.translate),
              ),
              ButtonSegment(
                value: 'en',
                label: Text(AppStrings.languageName('en')),
              ),
              ButtonSegment(
                value: 'ar',
                label: Text(AppStrings.languageName('ar')),
              ),
            ],
            selected: {controller.languageCode},
            onSelectionChanged: (value) =>
                controller.setLanguageCode(value.first),
          ),
          const SizedBox(height: 28),
          _SectionLabel(s.themeMode),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(s.system),
                icon: const Icon(Icons.brightness_auto),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(s.light),
                icon: const Icon(Icons.light_mode),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(s.dark),
                icon: const Icon(Icons.dark_mode),
              ),
            ],
            selected: {controller.themeMode},
            onSelectionChanged: (value) =>
                controller.setThemeMode(value.first),
          ),
          const SizedBox(height: 28),
          _SectionLabel(s.themeColor),
          Wrap(
            spacing: 14,
            runSpacing: 12,
            children: [
              for (final seed in AppSeed.values)
                _SeedSwatch(
                  seed: seed,
                  label: s.themeSeedName(seed.name),
                  semanticsLabel: s.seedThemeColor(s.themeSeedName(seed.name)),
                  selected: controller.seed == seed,
                  onTap: () => controller.setSeed(seed),
                ),
            ],
          ),
          const SizedBox(height: 28),
          _SectionLabel(s.units),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                label: Text('°C'),
                icon: Icon(Icons.thermostat),
              ),
              ButtonSegment(
                value: true,
                label: Text('°F'),
                icon: Icon(Icons.thermostat),
              ),
            ],
            selected: {controller.useFahrenheit},
            onSelectionChanged: (value) =>
                controller.setUseFahrenheit(value.first),
          ),
          const SizedBox(height: 12),
          Text(
            s.temperatureUnit,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<WindUnit>(
            segments: [
              for (final unit in WindUnit.values)
                ButtonSegment(
                  value: unit,
                  label: Text(s.unitLabel(unit.name)),
                ),
            ],
            selected: {controller.windUnit},
            onSelectionChanged: (value) =>
                controller.setWindUnit(value.first),
          ),
          const SizedBox(height: 12),
          Text(
            s.windSpeedUnit,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(s.hour24)),
              ButtonSegment(value: false, label: Text(s.hour12)),
            ],
            selected: {controller.use24Hour},
            onSelectionChanged: (value) =>
                controller.setUse24Hour(value.first),
          ),
          const SizedBox(height: 12),
          Text(
            s.timeFormat,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          _SectionLabel(s.updates),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 0, label: Text(s.off)),
              ButtonSegment(value: 10, label: Text(s.refreshLabel(10))),
              ButtonSegment(value: 30, label: Text(s.refreshLabel(30))),
              ButtonSegment(value: 60, label: Text(s.refreshLabel(60))),
            ],
            selected: {controller.refreshMinutes},
            onSelectionChanged: (value) =>
                controller.setRefreshMinutes(value.first),
          ),
          const SizedBox(height: 12),
          Text(
            s.autoRefresh,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          _SectionLabel(s.data),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.refresh),
                  title: Text(s.refreshNow),
                  subtitle: Text(s.getNewestForecast),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await controller.load();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          controller.error == null
                              ? s.weatherUpToDate
                              : s.errorText(controller.error),
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_outlined),
                  title: Text(s.weatherData),
                  subtitle: Text(s.dataSourceDescription),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: Text(s.clearSavedCities),
                  onTap: () => _confirmClear(context, controller),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          _SectionLabel(s.about),
          Card(
            child: ListTile(
              leading: const Icon(Icons.wb_sunny_outlined),
              title: Text(s.weatherApp),
              subtitle: Text(s.aboutDescription),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(
      BuildContext context, AppController controller) async {
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.clearAllTitle),
        content: Text(s.clearAllBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.clear),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.clearSavedCities();
    }
  }
}

class _SeedSwatch extends StatelessWidget {
  const _SeedSwatch({
    required this.seed,
    required this.label,
    required this.semanticsLabel,
    required this.selected,
    required this.onTap,
  });

  final AppSeed seed;
  final String label;
  final String semanticsLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: seed.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? theme.colorScheme.onSurface
                        : Colors.transparent,
                    width: 2.5,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check, color: Colors.white, size: 22)
                    : null,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        s.isArabic ? text : text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: s.isArabic ? 0 : 1.1,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
