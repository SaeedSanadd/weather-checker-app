/// A named place the user searched for and saved.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.countryCode = '',
    this.country = '',
    this.region = '',
  });

  /// From one entry of Open-Meteo's geocoding `results` array.
  factory Place.fromOpenMeteoGeocoding(Map<String, dynamic> json) => Place(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        countryCode: json['country_code'] as String? ?? '',
        country: json['country'] as String? ?? '',
        region: json['admin1'] as String? ?? '',
      );

  /// From this app's own storage format (see [toJson]).
  factory Place.fromJson(Map<String, dynamic> json) => Place(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        countryCode: json['countryCode'] as String? ?? '',
        country: json['country'] as String? ?? '',
        region: json['region'] as String? ?? '',
      );

  /// Stable id from the geocoding service.
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String countryCode;
  final String country;

  /// State, province or governorate.
  final String region;

  /// "Alexandria, EG".
  String get label => countryCode.isEmpty ? name : '$name, $countryCode';

  /// "Alexandria Governorate, Egypt" (repeats of the name are skipped).
  String get detail => [region, country]
      .where((s) => s.isNotEmpty && s != name)
      .toSet()
      .join(', ');

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'countryCode': countryCode,
        'country': country,
        'region': region,
      };

  @override
  bool operator ==(Object other) => other is Place && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
