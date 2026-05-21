/// Filters for artisan search queries.
///
/// All fields optional — null means "no filter" for that criterion.
/// Pagination: page (0-indexed) and limit (default 20 per SRCH-07).
class SearchFilters {
  final String? categorySlug;
  final String? zoneName;
  final double? minRating;
  final int? maxFee; // FCFA
  final String? query; // Full-text search
  final int page;
  final int limit;

  const SearchFilters({
    this.categorySlug,
    this.zoneName,
    this.minRating,
    this.maxFee,
    this.query,
    this.page = 0,
    this.limit = 20, // SRCH-07
  });

  /// Calculate OFFSET for GraphQL pagination.
  int get offset => page * limit;

  /// Create a copy with optional field overrides.
  SearchFilters copyWith({
    String? categorySlug,
    String? zoneName,
    double? minRating,
    int? maxFee,
    String? query,
    int? page,
    int? limit,
  }) {
    return SearchFilters(
      categorySlug: categorySlug ?? this.categorySlug,
      zoneName: zoneName ?? this.zoneName,
      minRating: minRating ?? this.minRating,
      maxFee: maxFee ?? this.maxFee,
      query: query ?? this.query,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }

  @override
  String toString() {
    return 'SearchFilters(page: $page, limit: $limit, '
        'category: $categorySlug, zone: $zoneName, '
        'minRating: $minRating, maxFee: $maxFee, query: $query)';
  }
}
