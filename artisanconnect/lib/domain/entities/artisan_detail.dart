import 'review.dart';

/// Domain entity for the full artisan detail screen.
///
/// Combines artisan profile data with categories, zones, and recent reviews.
/// This is the read-only detail view used by the ArtisanDetailScreen.
class ArtisanDetail {
  final String id;
  final String userId;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final String? bio;
  final int? yearsExperience;
  final int? minDisplacementFee;
  final bool isVerified;
  final bool isVerifiedPlus;
  final double averageRating;
  final int totalReviews;
  final int totalCompletedJobs;
  final List<String> categories;
  final List<String> zones;
  final List<Review> recentReviews;

  const ArtisanDetail({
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
    this.totalCompletedJobs = 0,
    this.categories = const [],
    this.zones = const [],
    this.recentReviews = const [],
  });
}
