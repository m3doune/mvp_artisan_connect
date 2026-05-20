/// Domain entity for artisan profile data.
///
/// Mirrors the `artisan_profiles` Postgres table exactly.
/// FCFA amounts are integers everywhere — never double.
class ArtisanProfile {
  final String id;
  final String userId;
  final String? bio;
  final int? yearsExperience;
  final int? minDisplacementFee; // FCFA — INTEGER, never double
  final List<String> paymentMethods; // ["cash", "wave", "orange_money"]
  final bool isVerified;
  final bool isVerifiedPlus;
  final String verificationStatus; // "pending" | "approved" | "rejected"
  final double averageRating;
  final int totalReviews;
  final int totalCompletedJobs;
  final List<String> categoryIds; // from artisan_profile_categories junction
  final List<String> zoneIds; // from artisan_profile_zones junction
  final DateTime createdAt;
  final DateTime updatedAt;

  const ArtisanProfile({
    required this.id,
    required this.userId,
    this.bio,
    this.yearsExperience,
    this.minDisplacementFee,
    this.paymentMethods = const [],
    this.isVerified = false,
    this.isVerifiedPlus = false,
    this.verificationStatus = 'pending',
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.totalCompletedJobs = 0,
    this.categoryIds = const [],
    this.zoneIds = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  /// Returns true when all required fields are set — gates KYC submission (D-01).
  bool get isComplete {
    if (bio == null || bio!.isEmpty) return false;
    if (yearsExperience == null) return false;
    if (minDisplacementFee == null) return false;
    if (paymentMethods.isEmpty) return false;
    if (categoryIds.isEmpty || categoryIds.length > 3) return false;
    if (zoneIds.isEmpty || zoneIds.length > 3) return false;
    return true;
  }

  ArtisanProfile copyWith({
    String? id,
    String? userId,
    String? bio,
    int? yearsExperience,
    int? minDisplacementFee,
    List<String>? paymentMethods,
    bool? isVerified,
    bool? isVerifiedPlus,
    String? verificationStatus,
    double? averageRating,
    int? totalReviews,
    int? totalCompletedJobs,
    List<String>? categoryIds,
    List<String>? zoneIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ArtisanProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bio: bio ?? this.bio,
      yearsExperience: yearsExperience ?? this.yearsExperience,
      minDisplacementFee: minDisplacementFee ?? this.minDisplacementFee,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      isVerified: isVerified ?? this.isVerified,
      isVerifiedPlus: isVerifiedPlus ?? this.isVerifiedPlus,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      totalCompletedJobs: totalCompletedJobs ?? this.totalCompletedJobs,
      categoryIds: categoryIds ?? this.categoryIds,
      zoneIds: zoneIds ?? this.zoneIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'ArtisanProfile(id: $id, userId: $userId, '
        'verificationStatus: $verificationStatus, isComplete: $isComplete)';
  }
}
