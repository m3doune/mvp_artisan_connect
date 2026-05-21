import '../../core/constants/seed_data.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/zone.dart';
import '../../domain/repositories/static_data_repository.dart';
import '../../services/isar_service.dart';
import '../datasources/remote/graphql/static_data_graphql_datasource.dart';

/// Implementation of StaticDataRepository.
///
/// Strategy: in-memory cache (seeded from SeedData constants) → GraphQL
/// fallback for fresh data. Isar persistence is deferred until the
/// isar_generator SDK compatibility issue is resolved.
///
/// [OFF-05]: Static data (zones, categories) is cached using SeedData
/// constants matching migrations/002_seed_data.sql. On first run, data is
/// loaded from these constants. The GraphQL datasource can refresh data.
class StaticDataRepositoryImpl implements StaticDataRepository {
  final StaticDataGraphqlDatasource _graphqlDatasource;
  final IsarService _isarService;

  // In-memory cache
  List<Zone>? _cachedZones;
  List<Category>? _cachedCategories;

  StaticDataRepositoryImpl({
    required StaticDataGraphqlDatasource graphqlDatasource,
    required IsarService isarService,
  })  : _graphqlDatasource = graphqlDatasource,
        _isarService = isarService;

  @override
  Future<List<Zone>> getZones() async {
    if (_cachedZones != null) return _cachedZones!;

    // Try GraphQL first (even for first load, prefer fresh data)
    try {
      final models = await _graphqlDatasource.fetchZones();
      if (models.isNotEmpty) {
        _cachedZones = models.map((m) => m.toDomain()).toList();
        return _cachedZones!;
      }
    } catch (_) {
      // GraphQL failed — fall through to seed data
    }

    // Fallback: static seed data
    _cachedZones = SeedData.zones
        .map((z) => Zone(
              id: z['id'] as String? ?? z['name'] as String,
              name: z['name'] as String,
              type: z['type'] as String? ?? 'commune',
              latitude: z['latitude'] as double?,
              longitude: z['longitude'] as double?,
              isActive: true,
            ))
        .toList();
    return _cachedZones!;
  }

  @override
  Future<List<Category>> getCategories() async {
    if (_cachedCategories != null) return _cachedCategories!;

    // Try GraphQL first
    try {
      final models = await _graphqlDatasource.fetchCategories();
      if (models.isNotEmpty) {
        _cachedCategories = models.map((m) => m.toDomain()).toList();
        return _cachedCategories!;
      }
    } catch (_) {
      // GraphQL failed — fall through to seed data
    }

    // Fallback: static seed data
    _cachedCategories = SeedData.categories
        .map((c) => Category(
              id: c['id'] as String? ?? c['slug'] as String,
              name: c['name'] as String,
              slug: c['slug'] as String,
              icon: c['icon'] as String? ?? '',
              description: c['description'] as String?,
              sortOrder: c['sortOrder'] as int? ?? 0,
              isActive: true,
            ))
        .toList();
    return _cachedCategories!;
  }

  @override
  Future<void> seedIfEmpty() async {
    // Pre-warm the in-memory cache from seed data
    if (_cachedZones == null) {
      await getZones();
    }
    if (_cachedCategories == null) {
      await getCategories();
    }
  }
}
