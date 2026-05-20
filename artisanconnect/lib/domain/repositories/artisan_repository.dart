import '../entities/artisan_profile.dart';

/// Abstract repository interface for artisan profile operations.
///
/// The presentation layer depends on this abstraction.
/// Implementation uses GraphQL against Nhost Hasura.
abstract class ArtisanRepository {
  /// Fetch an artisan profile by user ID.
  /// Returns null if no profile exists (user hasn't activated artisan role).
  Future<ArtisanProfile?> getProfile(String userId);

  /// Create a new artisan profile.
  /// Validates: categoryIds <= 3, zoneIds <= 3, paymentMethods non-empty,
  /// bio 1-200 chars, yearsExperience >= 0, minDisplacementFee >= 0.
  /// Throws ValidationException if validation fails.
  Future<ArtisanProfile> createProfile({
    required String userId,
    required String bio,
    required int yearsExperience,
    required int minDisplacementFee,
    required List<String> paymentMethods,
    required List<String> categoryIds,
    required List<String> zoneIds,
  });

  /// Update an existing artisan profile.
  /// Only non-null fields are updated.
  /// If categoryIds or zoneIds are provided, junction tables are updated
  /// (delete existing, insert new).
  Future<ArtisanProfile> updateProfile({
    required String artisanId,
    String? bio,
    int? yearsExperience,
    int? minDisplacementFee,
    List<String>? paymentMethods,
    List<String>? categoryIds,
    List<String>? zoneIds,
  });

  /// Delete an artisan profile and all associated data (cascade).
  Future<void> deleteProfile(String artisanId);
}
