import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/place.dart';
import '../state/app_controller.dart';
import 'search_screen.dart';

class CitiesScreen extends StatelessWidget {
  const CitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    final places = controller.places;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.savedCities),
        actions: [
          IconButton(
            tooltip: s.addACity,
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
        ],
      ),
      body: places.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_off,
                        size: 56, color: theme.colorScheme.outline),
                    const SizedBox(height: 12),
                    Text(s.noSavedCities),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const SearchScreen()),
                      ),
                      icon: const Icon(Icons.search),
                      label: Text(s.findACity),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: places.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, indent: 64),
              itemBuilder: (context, index) {
                final place = places[index];
                final selected = controller.selectedPlace?.id == place.id;
                final name = s.placeName(place.name,
                    isCurrentLocation: place.isCurrentLocation);
                return ListTile(
                  selected: selected,
                  leading: Icon(
                    place.isCurrentLocation
                        ? Icons.my_location
                        : Icons.location_city,
                    color: selected ? theme.colorScheme.primary : null,
                  ),
                  title: Text(name),
                  subtitle: Text(
                    place.subtitle.isEmpty
                        ? '${place.latitude.toStringAsFixed(2)}, '
                            '${place.longitude.toStringAsFixed(2)}'
                        : place.subtitle,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selected)
                        Icon(Icons.check, color: theme.colorScheme.primary),
                      IconButton(
                        tooltip: s.removePlace(name),
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _remove(context, place),
                      ),
                    ],
                  ),
                  onTap: () async {
                    await controller.selectPlace(place);
                    if (context.mounted) Navigator.of(context).pop();
                  },
                );
              },
            ),
      floatingActionButton: places.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              ),
              icon: const Icon(Icons.add),
              label: Text(s.addCity),
            ),
    );
  }

  Future<void> _remove(BuildContext context, Place place) async {
    final controller = AppScope.of(context);
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await controller.removePlace(place);
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(s.placeRemoved(place.name)),
        action: SnackBarAction(
          label: s.undo,
          onPressed: () => controller.addPlace(place),
        ),
      ),
    );
  }
}
