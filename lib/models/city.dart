/// Represents a geographic location returned by Open-Meteo Geocoding
/// or derived from device GPS coordinates.
class City {
  const City({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.country,
    this.admin1,
    this.countryCode,
    this.timezone,
  });

  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String? admin1;
  final String? countryCode;
  final String? timezone;

  /// Human-readable location subtitle such as "Maharashtra, India".
  String get subtitle {
    final parts = <String>[
      if (admin1 != null && admin1!.trim().isNotEmpty) admin1!.trim(),
      if (country.trim().isNotEmpty) country.trim(),
    ];
    return parts.join(', ');
  }

  /// Parses a single item from the Open-Meteo `results` array.
  factory City.fromJson(Map<String, dynamic> json) {
    final lat = (json['latitude'] as num?)?.toDouble();
    final lon = (json['longitude'] as num?)?.toDouble();
    if (lat == null || lon == null) {
      throw const FormatException('City JSON missing valid latitude/longitude');
    }

    return City(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name'] as String).trim()
          : 'Unknown City',
      latitude: lat,
      longitude: lon,
      country: (json['country'] as String?)?.trim() ?? '',
      admin1: (json['admin1'] as String?)?.trim(),
      countryCode: (json['country_code'] as String?)?.trim(),
      timezone: (json['timezone'] as String?)?.trim(),
    );
  }

  /// Serializes this [City] for local persistence.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'country': country,
    if (admin1 != null) 'admin1': admin1,
    if (countryCode != null) 'country_code': countryCode,
    if (timezone != null) 'timezone': timezone,
  };

  /// Safely parses a full Open-Meteo geocoding response.
  ///
  /// Returns an empty list when the `results` key is absent or null.
  static List<City> parseGeocodingResponse(Map<String, dynamic> json) {
    final results = json['results'];
    if (results is! List) {
      return const [];
    }

    return results
        .whereType<Map<String, dynamic>>()
        .map(City.fromJson)
        .toList(growable: false);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is City &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(id, name, latitude, longitude);
}
