import '../../domain/entities/artisan_profile.dart';

/// Data model for artisan_profiles table.
/// Maps snake_case GraphQL response keys to camelCase Dart fields.
class ArtisanProfileModel extends ArtisanProfile {
  const ArtisanProfileModel({
    required super.id,
    required super.userId,
    super.bio,
    super.yearsExperience,
    super.minDisplacementFee,
    super.paymentMethods = const [],
    super.isVerified = false,
    super.isVerifiedPlus = false,
    super.verificationStatus = 'pending',
    super.averageRating = 0.0,
    super.totalReviews = 0,
    super.totalCompletedJobs = 0,
    super.categoryIds = const [],
    super.zoneIds = const [],
    required super.createdAt,
    required super.updatedAt,
  });

  /// Parse from GraphQL response (snake_case keys from Hasura).
  factory ArtisanProfileModel.fromJson(Map<String, dynamic> json) {
    // Extract category IDs from junction table
    final categoryIds = _extractIds(
      json['artisan_profile_categories'] as List<dynamic>?,
      'category_id',
    );

    // Extract zone IDs from junction table
    final zoneIds = _extractIds(
      json['artisan_profile_zones'] as List<dynamic>?,
      'zone_id',
    );

    // Parse payment_methods JSONB array
    final paymentMethods = _parseStringList(json['payment_methods']);

    return ArtisanProfileModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      bio: json['bio'] as String?,
      yearsExperience: json['years_experience'] as int?,
      minDisplacementFee: json['min_displacement_fee'] as int?,
      paymentMethods: paymentMethods,
      isVerified: json['is_verified'] as bool? ?? false,
      isVerifiedPlus: json['is_verified_plus'] as bool? ?? false,
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      averageRating: _toDouble(json['average_rating']),
      totalReviews: json['total_reviews'] as int? ?? 0,
      totalCompletedJobs: json['total_completed_jobs'] as int? ?? 0,
      categoryIds: categoryIds,
      zoneIds: zoneIds,
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
    );
  }

  /// Serialize to JSON for GraphQL mutations.
  /// Only includes fields being updated.
  Map<String, dynamic> toJson() {
    return {
      if (bio != null) 'bio': bio,
      if (yearsExperience != null) 'years_experience': yearsExperience,
      if (minDisplacementFee != null)
        'min_displacement_fee': minDisplacementFee,
      'payment_methods': paymentMethods,
    };
  }

  /// Create from domain entity.
  factory ArtisanProfileModel.fromEntity(ArtisanProfile entity) {
    return ArtisanProfileModel(
      id: entity.id,
      userId: entity.userId,
      bio: entity.bio,
      yearsExperience: entity.yearsExperience,
      minDisplacementFee: entity.minDisplacementFee,
      paymentMethods: entity.paymentMethods,
      isVerified: entity.isVerified,
      isVerifiedPlus: entity.isVerifiedPlus,
      verificationStatus: entity.verificationStatus,
      averageRating: entity.averageRating,
      totalReviews: entity.totalReviews,
      totalCompletedJobs: entity.totalCompletedJobs,
      categoryIds: entity.categoryIds,
      zoneIds: entity.zoneIds,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Convert to domain entity.
  ArtisanProfile toDomain() {
    return ArtisanProfile(
      id: id,
      userId: userId,
      bio: bio,
      yearsExperience: yearsExperience,
      minDisplacementFee: minDisplacementFee,
      paymentMethods: paymentMethods,
      isVerified: isVerified,
      isVerifiedPlus: isVerifiedPlus,
      verificationStatus: verificationStatus,
      averageRating: averageRating,
      totalReviews: totalReviews,
      totalCompletedJobs: totalCompletedJobs,
      categoryIds: categoryIds,
      zoneIds: zoneIds,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // --- Helpers ---

  static List<String> _extractIds(
    List<dynamic>? list,
    String key,
  ) {
    if (list == null) return [];
    return list
        .map((e) => (e as Map<String, dynamic>)[key] as String?)
        .whereType<String>()
        .toList();
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      // Handle JSONB stored as string
      try {
        final parsed = <String>[];
        // Simple parsing for ["a","b","c"] format
        final cleaned = value.replaceAll(RegExp(r'[\[\]"]'), '');
        if (cleaned.isNotEmpty) {
          parsed.addAll(cleaned.split(',').map((e) => e.trim()));
        }
        return parsed;
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) return DateTime.parse(value);
    return DateTime.now();
  }
}
