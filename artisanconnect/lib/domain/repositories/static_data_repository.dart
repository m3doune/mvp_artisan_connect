import '../entities/category.dart';
import '../entities/zone.dart';

/// Abstract repository for static reference data (zones, categories).
///
/// Uses Isar-first strategy: checks local cache first, falls back to
/// GraphQL fetch, then seeds Isar for offline availability (OFF-05).
abstract class StaticDataRepository {
  /// Returns all active zones from cache or network.
  Future<List<Zone>> getZones();

  /// Returns all active categories from cache or network.
  Future<List<Category>> getCategories();

  /// Seed Isar with static data if empty.
  /// Called on first app launch to populate offline cache.
  Future<void> seedIfEmpty();
}
