/// Domain entity for a geographic zone (Dakar commune or quartier).
///
/// Mirrors the `zones` Postgres table: id, name, type, coordinates, is_active.
/// FCFA and coordinates use exact types from schema.
class Zone {
  final String id;
  final String name;
  final String type; // 'commune' | 'quartier'
  final double? latitude;
  final double? longitude;
  final bool isActive;

  const Zone({
    required this.id,
    required this.name,
    required this.type,
    this.latitude,
    this.longitude,
    this.isActive = true,
  });

  /// Copy with optional field overrides.
  Zone copyWith({
    String? id,
    String? name,
    String? type,
    double? latitude,
    double? longitude,
    bool? isActive,
  }) {
    return Zone(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'Zone(id: $id, name: $name, type: $type)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Zone && id == other.id && name == other.name;

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}
