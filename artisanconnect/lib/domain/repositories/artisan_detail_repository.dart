import '../entities/artisan_detail.dart';

/// Abstract repository interface for artisan detail data.
///
/// The presentation layer depends on this abstraction.
/// Implementation uses GraphQL against Nhost Hasura.
abstract class ArtisanDetailRepository {
  /// Fetch full artisan detail by artisan profile ID.
  /// Returns null if no profile exists.
  Future<ArtisanDetail?> getArtisanDetail(String artisanId);
}
