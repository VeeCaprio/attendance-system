/// Konfigurasi lokasi kantor dari server.
class OfficeModel {
  final bool configured;
  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int radiusMeters;
  final int maxAccuracyMeters;
  final bool enforceGeofence;

  const OfficeModel({
    required this.configured,
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
    required this.radiusMeters,
    required this.maxAccuracyMeters,
    required this.enforceGeofence,
  });

  factory OfficeModel.fromJson(Map<String, dynamic> json) {
    final latitude = (json['latitude'] as num?)?.toDouble();
    final longitude = (json['longitude'] as num?)?.toDouble();
    return OfficeModel(
      configured: json['configured'] == true ||
          (latitude != null && longitude != null),
      name: json['name']?.toString() ?? 'Kantor Pusat',
      address: json['address']?.toString(),
      latitude: latitude,
      longitude: longitude,
      radiusMeters: (json['radius_meters'] as num?)?.toInt() ?? 100,
      maxAccuracyMeters:
          (json['max_accuracy_meters'] as num?)?.toInt() ?? 100,
      enforceGeofence: json['enforce_geofence'] == true,
    );
  }

  bool get hasCoordinate => latitude != null && longitude != null;

  static const empty = OfficeModel(
    configured: false,
    name: 'Kantor Pusat',
    radiusMeters: 100,
    maxAccuracyMeters: 100,
    enforceGeofence: false,
  );
}
