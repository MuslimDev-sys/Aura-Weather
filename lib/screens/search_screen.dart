import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/place.dart';
import '../services/weather_api.dart';
import '../state/app_controller.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _api = WeatherApi();
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  List<Place> _results = const [];
  bool _loading = false;
  bool _locating = false;
  String? _error;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    setState(() {
      _query = value;
      if (value.trim().isEmpty) {
        _results = const [];
        _error = null;
        _loading = false;
      }
    });
    if (value.trim().isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(value));
  }

  Future<void> _search(String value) async {
    final query = value.trim();
    if (query.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final language = AppStrings.of(context).locale.languageCode;
      final results = await _api.searchPlaces(query, language: language);
      if (!mounted || _query.trim() != query) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } on WeatherException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _select(Place place) async {
    final controller = AppScope.of(context);
    await controller.addPlace(place);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _useLocation() async {
    final controller = AppScope.of(context);
    final s = AppStrings.of(context);
    setState(() => _locating = true);
    final message = await controller.useCurrentLocation();
    if (!mounted) return;
    setState(() => _locating = false);
    if (message == null) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.errorText(message))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.searchCity),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: s.cityNameHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: s.clearShort,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _textController.clear();
                          _onChanged('');
                          _focusNode.requestFocus();
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: _locating
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                  title: Text(s.useCurrentLocation),
                  subtitle: Text(s.findWeatherHere),
                  onTap: _locating ? null : _useLocation,
                ),
                const Divider(),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          s.errorText(_error),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: () => _search(_query),
                          child: Text(s.tryAgain),
                        ),
                      ],
                    ),
                  ),
                if (!_loading &&
                    _error == null &&
                    _results.isEmpty &&
                    _query.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: Text(s.noCityFound)),
                  ),
                if (!_loading && _error == null && _query.trim().isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        s.typeToSearch,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                for (final place in _results)
                  ListTile(
                    leading: const Icon(Icons.location_city),
                    title: Text(s.placeName(place.name,
                        isCurrentLocation: place.isCurrentLocation)),
                    subtitle: place.subtitle.isEmpty
                        ? Text(
                            '${place.latitude.toStringAsFixed(2)}, '
                            '${place.longitude.toStringAsFixed(2)}',
                          )
                        : Text(place.subtitle),
                    trailing: Icon(
                      Icons.add_circle_outline,
                      color: theme.colorScheme.primary,
                    ),
                    onTap: () => _select(place),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
