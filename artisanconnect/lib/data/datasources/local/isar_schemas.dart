/// Isar collection schemas for offline caching.
///
/// To enable actual Isar persistence:
/// 1. Add `isar_generator` to dev_dependencies
/// 2. Uncomment the `part` directives below
/// 3. Run `dart run build_runner build`
///
/// For now, these serve as the schema contract — the actual caching
/// in StaticDataRepositoryImpl uses in-memory storage backed by SeedData,
/// with Isar integration as a future optimization.

class IsarZone {
  final String id;
  final String name;
  final String type;
  final double? latitude;
  final double? longitude;
  final bool isActive;

  const IsarZone({
    required this.id,
    required this.name,
    this.type = 'commune',
    this.latitude,
    this.longitude,
    this.isActive = true,
  });
}

class IsarCategory {
  final String id;
  final String name;
  final String slug;
  final String icon;
  final String? description;
  final int sortOrder;
  final bool isActive;

  const IsarCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.icon = '',
    this.description,
    this.sortOrder = 0,
    this.isActive = true,
  });
}
