import '../../domain/entities/artisan_search_result.dart';

/// Data model for artisan search results.
/// Maps snake_case GraphQL response keys to camelCase Dart fields.
///
/// The GraphQL response includes data from joined tables:
/// - profiles (first_name, last_name, avatar_url)
/// - artisan_profile_categories → categories (name, slug)
/// - artisan_profile_zones → zones (name)
class ArtisanSearchResultModel extends ArtisanSearchResult {
  const ArtisanSearchResultModel({
    required super.id,
    required super.userId,
    super.firstName,
    super.lastName,
    super.avatarUrl,
    super.bio,
    super.yearsExperience,
    super.minDisplacementFee,
    super.isVerified = false,
    super.isVerifiedPlus = false,
    super.averageRating = 0.0,
    super.totalReviews = 0,
    super.primaryCategory,
    super.primaryZone,
  });

  /// Parse from GraphQL response (snake_case keys from Hasura).
  ///
  /// Expects nested joins:
  /// ```json
  /// {
  ///   "id": "...",
  ///   "user_id": "...",
  ///   "profile": { "first_name": "...", "last_name": "...", "avatar_url": "..." },
  ///   "artisan_profile_categories": [ { "category": { "name": "..." } } ],
  ///   "artisan_profile_zones": [ { "zone": { "name": "..." } } ]
  /// }
  /// ```
  factory ArtisanSearchResultModel.fromJson(Map<String, dynamic> json) {
    // Extract profile data from the nested object relationship
    String? firstName;
    String? lastName;
    String? avatarUrl;

    final profile = json['profile'] as Map<String, dynamic>?;
    if (profile != null) {
      firstName = profile['first_name'] as String?;
      lastName = profile['last_name'] as String?;
      avatarUrl = profile['avatar_url'] as String?;
    }

    // Extract primary category (first from junction array)
    String? primaryCategory;
    final categories = json['artisan_profile_categories'] as List<dynamic>?;
    if (categories != null && categories.isNotEmpty) {
      final firstCat = categories.first as Map<String, dynamic>;
      final category = firstCat['category'] as Map<String, dynamic>?;
      if (category != null) {
        primaryCategory = category['name'] as String?;
      }
    }

    // Extract primary zone (first from junction array)
    String? primaryZone;
    final zones = json['artisan_profile_zones'] as List<dynamic>?;
    if (zones != null && zones.isNotEmpty) {
      final firstZone = zones.first as Map<String, dynamic>;
      final zone = firstZone['zone'] as Map<String, dynamic>?;
      if (zone != null) {
        primaryZone = zone['name'] as String?;
      }
    }

    return ArtisanSearchResultModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      firstName: firstName,
      lastName: lastName,
      avatarUrl: avatarUrl,
      bio: json['bio'] as String?,
      yearsExperience: json['years_experience'] as int?,
      minDisplacementFee: json['min_displacement_fee'] as int?,
      isVerified: json['is_verified'] as bool? ?? false,
      isVerifiedPlus: json['is_verified_plus'] as bool? ?? false,
      averageRating: _toDouble(json['average_rating']),
      totalReviews: json['total_reviews'] as int? ?? 0,
      primaryCategory: primaryCategory,
      primaryZone: primaryZone,
    );
  }

  /// Convert to domain entity.
  ArtisanSearchResult toDomain() {
    return ArtisanSearchResult(
      id: id,
      userId: userId,
      firstName: firstName,
      lastName: lastName,
      avatarUrl: avatarUrl,
      bio: bio,
      yearsExperience: yearsExperience,
      minDisplacementFee: minDisplacementFee,
      isVerified: isVerified,
      isVerifiedPlus: isVerifiedPlus,
      averageRating: averageRating,
      totalReviews: totalReviews,
      primaryCategory: primaryCategory,
      primaryZone: primaryZone,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
