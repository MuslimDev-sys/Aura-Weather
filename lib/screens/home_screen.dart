import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../state/app_controller.dart';
import '../theme/weather_palette.dart';
import '../utils/weather_visuals.dart';
import '../widgets/weather_widgets.dart';
import 'cities_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final palette = WeatherPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    final bundle = controller.weather;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final sidePadding = screenWidth > 800 ? (screenWidth - 760) / 2 : 20.0;
    final colors = weatherGradient(
      bundle?.current.weatherCode ?? 1,
      isDay: bundle?.current.isDay ?? true,
      scheme: scheme,
    );

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _TopBar(
                palette: palette,
                sidePadding: sidePadding,
              ),
              if (controller.loading && controller.hasData)
                LinearProgressIndicator(
                  minHeight: 2,
                  backgroundColor: Colors.transparent,
                  color: palette.foreground,
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.refresh,
                  color: scheme.primary,
                  backgroundColor: scheme.surface,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      ..._buildBody(
                          context, controller, palette, sidePadding),
                      const SliverToBoxAdapter(child: SizedBox(height: 32)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBody(
    BuildContext context,
    AppController controller,
    WeatherPalette palette,
    double sidePadding,
  ) {
    final s = AppStrings.of(context);
    if (!controller.initialized ||
        (controller.loading && !controller.hasData)) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: CircularProgressIndicator(color: palette.foreground),
          ),
        ),
      ];
    }

    if (!controller.hasData) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off, size: 64, color: palette.icon),
                const SizedBox(height: 16),
                Text(
                  s.noWeatherData,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.foreground,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  controller.error == null
                      ? s.checkConnection
                      : s.errorText(controller.error),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.muted),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => controller.load(showSpinner: true),
                  icon: const Icon(Icons.refresh),
                  label: Text(s.tryAgain),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    final bundle = controller.weather!;
    return [
      SliverPadding(
        padding: EdgeInsetsDirectional.fromSTEB(sidePadding, 8, sidePadding, 0),
        sliver: SliverList.list(
          children: [
            if (controller.error != null) ...[
              _NoticeBanner(
                icon: Icons.cloud_off,
                title: s.showingSavedData,
                message: s.errorText(controller.error),
                onRetry: controller.load,
              ),
              const SizedBox(height: 16),
            ] else if (controller.fromCache) ...[
              _NoticeBanner(
                icon: Icons.offline_bolt,
                title: s.savedData,
                message: s.savedForecastNote,
              ),
              const SizedBox(height: 16),
            ],
            CurrentHeader(controller: controller),
            const SizedBox(height: 24),
            HourlySection(controller: controller),
            const SizedBox(height: 24),
            DailySection(controller: controller),
            const SizedBox(height: 24),
            DetailsSection(controller: controller),
            const SizedBox(height: 24),
            AirQualitySection(controller: controller),
            const SizedBox(height: 24),
            SunSection(controller: controller),
            const SizedBox(height: 20),
            Center(
              child: Text(
                s.updatedLabel(
                  monthDayLabel(bundle.fetchedAt.toLocal(),
                      locale: 'en'),
                  clockLabel(bundle.fetchedAt.toLocal(),
                      use24Hour: controller.use24Hour,
                      locale: 'en'),
                ),
                style: TextStyle(color: palette.muted, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    ];
  }
}

/// Fixed header. It does not float over the list, so the city name and
/// the clock can never overlap the content.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.palette, required this.sidePadding});

  final WeatherPalette palette;
  final double sidePadding;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final s = AppStrings.of(context);
    final place = controller.selectedPlace;
    final subtitle = place?.isCurrentLocation == true
        ? s.currentLocation
        : (place?.subtitle.isNotEmpty == true ? place!.subtitle : s.weather);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(sidePadding, 4, sidePadding - 10, 2),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (place?.isCurrentLocation == true) ...[
                      Icon(Icons.my_location, size: 15, color: palette.icon),
                      const SizedBox(width: 5),
                    ],
                    Flexible(
                      child: Text(
                        s.placeName(place?.name ?? '',
                            isCurrentLocation:
                                place?.isCurrentLocation ?? false),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.foreground,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
          _TopBarAction(
            tooltip: s.searchCity,
            icon: Icons.search,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          if (controller.locating)
            SizedBox(
              width: 42,
              height: 42,
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: palette.foreground,
                  ),
                ),
              ),
            )
          else
            _TopBarAction(
              tooltip: s.useMyLocation,
              icon: Icons.my_location,
              onPressed: () => _useLocation(context, controller),
            ),
          _TopBarAction(
            tooltip: s.savedCities,
            icon: Icons.bookmarks_outlined,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CitiesScreen()),
            ),
          ),
          _TopBarAction(
            tooltip: s.settings,
            icon: Icons.settings_outlined,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _useLocation(
      BuildContext context, AppController controller) async {
    final s = AppStrings.of(context);
    final message = await controller.useCurrentLocation();
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.errorText(message))),
      );
    }
  }
}

class _TopBarAction extends StatelessWidget {
  const _TopBarAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 42, height: 42),
      padding: EdgeInsets.zero,
      icon: Icon(icon),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    final s = AppStrings.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon, color: palette.icon, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: palette.foreground,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(color: palette.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: () => onRetry!(),
              child: Text(s.retry),
            ),
        ],
      ),
    );
  }
}
