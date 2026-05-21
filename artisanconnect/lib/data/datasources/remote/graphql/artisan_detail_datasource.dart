import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;

import '../graphql_client.dart';
import '../../../../domain/entities/artisan_detail.dart';
import '../../../../domain/entities/review.dart';

/// GraphQL datasource for artisan detail with reviews.
///
/// Fetches a single artisan profile by its primary key with nested
/// profile data, categories, zones, and recent reviews (max 10).
class ArtisanDetailDatasource {
  final GraphqlClient _graphql;

  ArtisanDetailDatasource(nhost_auth.NhostClient nhost)
      : _graphql = GraphqlClient(nhost: nhost);

  /// Fetch full artisan detail by artisan ID.
  /// Returns null if no profile exists.
  Future<ArtisanDetail?> getArtisanDetail(String artisanId) async {
    const query = r'''
      query GetArtisanDetail($artisanId: uuid!) {
        artisan_profiles_by_pk(id: $artisanId) {
          id
          user_id
          bio
          years_experience
          min_displacement_fee
          is_verified
          is_verified_plus
          average_rating
          total_reviews
          total_completed_jobs
          profile {
            first_name
            last_name
            avatar_url
            phone
          }
          artisan_profile_categories {
            category {
              name
              slug
            }
          }
          artisan_profile_zones {
            zone {
              name
            }
          }
          reviews(order_by: { created_at: desc }, limit: 10) {
            id
            rating
            tags
            comment
            artisan_response
            artisan_response_at
            created_at
            customer: profile {
              first_name
              last_name
            }
          }
        }
      }
    ''';

    final data = await _graphql.request(
      query,
      variables: {'artisanId': artisanId},
    );

    final profile = data['artisan_profiles_by_pk']
        as Map<String, dynamic>?;
    if (profile == null) return null;

    return _parseArtisanDetail(profile);
  }

  ArtisanDetail _parseArtisanDetail(Map<String, dynamic> json) {
    // Profile info
    final profileData = json['profile'] as Map<String, dynamic>?;

    // Categories
    final categories = <String>[];
    final catList =
        json['artisan_profile_categories'] as List<dynamic>?;
    if (catList != null) {
      for (final item in catList) {
        final cat = (item as Map<String, dynamic>)['category']
            as Map<String, dynamic>?;
        if (cat != null) {
          final name = cat['name'] as String?;
          if (name != null) categories.add(name);
        }
      }
    }

    // Zones
    final zones = <String>[];
    final zoneList =
        json['artisan_profile_zones'] as List<dynamic>?;
    if (zoneList != null) {
      for (final item in zoneList) {
        final zone = (item as Map<String, dynamic>)['zone']
            as Map<String, dynamic>?;
        if (zone != null) {
          final name = zone['name'] as String?;
          if (name != null) zones.add(name);
        }
      }
    }

    // Reviews
    final reviews = <Review>[];
    final reviewList = json['reviews'] as List<dynamic>?;
    if (reviewList != null) {
      for (final item in reviewList) {
        final reviewJson = item as Map<String, dynamic>;
        final customerJson =
            reviewJson['customer'] as Map<String, dynamic>?;

        final tags = <String>[];
        final rawTags = reviewJson['tags'];
        if (rawTags is List) {
          for (final t in rawTags) {
            tags.add(t.toString());
          }
        }

        reviews.add(Review(
          id: reviewJson['id'] as String? ?? '',
          customerFirstName: customerJson?['first_name'] as String? ?? '',
          customerLastName: customerJson?['last_name'] as String? ?? '',
          rating: reviewJson['rating'] as int? ?? 0,
          tags: tags,
          comment: reviewJson['comment'] as String?,
          artisanResponse: reviewJson['artisan_response'] as String?,
          artisanResponseAt: _parseDateTime(
            reviewJson['artisan_response_at'],
          ),
          createdAt: _parseDateTime(reviewJson['created_at']) ??
              DateTime.now(),
        ));
      }
    }

    return ArtisanDetail(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      firstName: profileData?['first_name'] as String?,
      lastName: profileData?['last_name'] as String?,
      avatarUrl: profileData?['avatar_url'] as String?,
      bio: json['bio'] as String?,
      yearsExperience: json['years_experience'] as int?,
      minDisplacementFee: json['min_displacement_fee'] as int?,
      isVerified: json['is_verified'] as bool? ?? false,
      isVerifiedPlus: json['is_verified_plus'] as bool? ?? false,
      averageRating: _toDouble(json['average_rating']),
      totalReviews: json['total_reviews'] as int? ?? 0,
      totalCompletedJobs: json['total_completed_jobs'] as int? ?? 0,
      categories: categories,
      zones: zones,
      recentReviews: reviews,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
