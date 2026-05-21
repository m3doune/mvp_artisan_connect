import '../../domain/entities/zone.dart';

/// Data model for zones table.
/// Maps snake_case GraphQL response keys to camelCase Dart fields.
class ZoneModel extends Zone {
  const ZoneModel({
    required super.id,
    required super.name,
    required super.type,
    super.latitude,
    super.longitude,
    super.isActive = true,
  });

  /// Parse from GraphQL response (snake_case keys from Hasura).
  factory ZoneModel.fromJson(Map<String, dynamic> json) {
    // Coordinates are returned from PostGIS as GeoJSON
    double? lat;
    double? lng;
    if (json['coordinates'] != null) {
      final coords = json['coordinates'] as Map<String, dynamic>?;
      if (coords != null && coords['coordinates'] is List) {
        final list = coords['coordinates'] as List;
        if (list.length >= 2) {
          lng = (list[0] as num).toDouble();
          lat = (list[1] as num).toDouble();
        }
      }
    }

    return ZoneModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'commune',
      latitude: lat,
      longitude: lng,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  /// Create from domain entity.
  factory ZoneModel.fromEntity(Zone entity) {
    return ZoneModel(
      id: entity.id,
      name: entity.name,
      type: entity.type,
      latitude: entity.latitude,
      longitude: entity.longitude,
      isActive: entity.isActive,
    );
  }

  /// Convert to domain entity.
  Zone toDomain() {
    return Zone(
      id: id,
      name: name,
      type: type,
      latitude: latitude,
      longitude: longitude,
      isActive: isActive,
    );
  }
}
