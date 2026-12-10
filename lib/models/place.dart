class Place {
  const Place({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
    this.isCurrentLocation = false,
    this.nameLanguage = 'en',
  });

  final String name;
  final String? region;
  final String? country;
  final double latitude;
  final double longitude;
  final bool isCurrentLocation;

  /// The language of [name], [region] and [country].
  final String nameLanguage;

  // The id uses the coordinates, so a new language does not change it.
  String get id => isCurrentLocation
      ? 'current'
      : '${latitude.toStringAsFixed(3)}_${longitude.toStringAsFixed(3)}';

  String get subtitle {
    final parts = <String>[
      if (region != null && region!.isNotEmpty && region != name) region!,
      if (country != null && country!.isNotEmpty && country != name) country!,
    ];
    return parts.join(', ');
  }

  Place copyWith({String? name, bool? isCurrentLocation}) => Place(
        name: name ?? this.name,
        latitude: latitude,
        longitude: longitude,
        region: region,
        country: country,
        isCurrentLocation: isCurrentLocation ?? this.isCurrentLocation,
        nameLanguage: nameLanguage,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'region': region,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
        'isCurrentLocation': isCurrentLocation,
        'nameLanguage': nameLanguage,
      };

  factory Place.fromJson(Map<String, dynamic> json) => Place(
        name: json['name'] as String? ?? '',
        region: json['region'] as String?,
        country: json['country'] as String?,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        isCurrentLocation: json['isCurrentLocation'] as bool? ?? false,
        nameLanguage: json['nameLanguage'] as String? ?? 'en',
      );
}
