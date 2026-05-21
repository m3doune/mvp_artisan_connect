import '../entities/artisan_search_result.dart';
import '../entities/search_filters.dart';

/// Abstract repository interface for artisan search.
///
/// The presentation layer depends on this abstraction.
/// Implementation uses GraphQL against Nhost Hasura.
abstract class SearchRepository {
  /// Search for artisans matching the given filters.
  ///
  /// Supports filtering by:
  /// - Category slug (SRCH-01) via artisan_profile_categories junction
  /// - Zone name (SRCH-02) via artisan_profile_zones junction
  /// - Minimum rating (SRCH-03) on average_rating
  /// - Maximum displacement fee (SRCH-04) on min_displacement_fee
  /// - Full-text search (SRCH-06) on search_vector
  ///
  /// Results sorted by relevanceScore DESC, then averageRating DESC.
  /// Paginated at 20 results per page (SRCH-07).
  Future<List<ArtisanSearchResult>> searchArtisans(SearchFilters filters);
}
