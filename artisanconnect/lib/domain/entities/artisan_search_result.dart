/// Domain entity for an artisan search result.
///
/// Contains computed `relevanceScore` matching the Postgres
/// `artisan_search_score` function exactly (D-13):
///   (averageRating * 0.5) + (isVerified ? 0.3 : 0) + (isVerifiedPlus ? 0.2 : 0)
class ArtisanSearchResult {
  final String id;
  final String userId;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final String? bio;
  final int? yearsExperience;
  final int? minDisplacementFee; // FCFA — INTEGER, never double
  final bool isVerified;
  final bool isVerifiedPlus;
  final double averageRating;
  final int totalReviews;
  final String? primaryCategory;
  final String? primaryZone;

  const ArtisanSearchResult({
    required this.id,
    required this.userId,
    this.firstName,
    this.lastName,
    this.avatarUrl,
    this.bio,
    this.yearsExperience,
    this.minDisplacementFee,
    this.isVerified = false,
    this.isVerifiedPlus = false,
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.primaryCategory,
    this.primaryZone,
  });

  /// Relevance score matching Postgres artisan_search_score function.
  ///
  /// Formula: (avg_rating × 0.5) + (is_verified × 0.3) + (is_verified_plus × 0.2)
  /// This MUST match the PostgreSQL function exactly (D-13).
  double get relevanceScore {
    return (averageRating * 0.5) +
        (isVerified ? 0.3 : 0.0) +
        (isVerifiedPlus ? 0.2 : 0.0);
  }
}
