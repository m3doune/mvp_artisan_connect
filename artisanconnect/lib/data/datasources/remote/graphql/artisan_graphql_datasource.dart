import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;

import '../../../../core/errors/app_exception.dart';
import '../../../datasources/remote/graphql_client.dart';
import '../../../models/artisan_profile_model.dart';

/// GraphQL datasource for artisan profile CRUD operations.
///
/// Executes queries and mutations against Nhost Hasura using exact
/// snake_case column names from migrations/001_core_schema.sql.
class ArtisanGraphqlDatasource {
  final GraphqlClient _graphql;

  ArtisanGraphqlDatasource(nhost_auth.NhostClient nhost)
      : _graphql = GraphqlClient(nhost: nhost);

  /// Fetch an artisan profile by user ID.
  /// Returns null if no profile exists.
  Future<ArtisanProfileModel?> getProfile(String userId) async {
    const query = r'''
      query GetArtisanProfile($userId: uuid!) {
        artisan_profiles(where: { user_id: { _eq: $userId } }) {
          id
          user_id
          bio
          years_experience
          min_displacement_fee
          payment_methods
          is_verified
          is_verified_plus
          verification_status
          average_rating
          total_reviews
          total_completed_jobs
          artisan_profile_categories { category_id }
          artisan_profile_zones { zone_id }
          created_at
          updated_at
        }
      }
    ''';

    final data = await _graphql.request(
      query,
      variables: {'userId': userId},
    );

    final profiles = data['artisan_profiles'] as List<dynamic>?;
    if (profiles == null || profiles.isEmpty) return null;

    return ArtisanProfileModel.fromJson(
      profiles.first as Map<String, dynamic>,
    );
  }

  /// Create a new artisan profile with junction rows for categories and zones.
  Future<ArtisanProfileModel> createProfile({
    required String userId,
    required String bio,
    required int yearsExperience,
    required int minDisplacementFee,
    required List<String> paymentMethods,
    required List<String> categoryIds,
    required List<String> zoneIds,
  }) async {
    // Step 1: Create the artisan profile
    const mutation = r'''
      mutation CreateArtisanProfile($input: artisan_profiles_insert_input!) {
        insert_artisan_profiles_one(object: $input) {
          id
          user_id
          bio
          years_experience
          min_displacement_fee
          payment_methods
          verification_status
          created_at
          updated_at
        }
      }
    ''';

    final data = await _graphql.request(
      mutation,
      variables: {
        'input': {
          'user_id': userId,
          'bio': bio,
          'years_experience': yearsExperience,
          'min_displacement_fee': minDisplacementFee,
          'payment_methods': paymentMethods,
          'verification_status': 'pending',
        },
      },
    );

    final profile = data['insert_artisan_profiles_one'] as Map<String, dynamic>;
    final artisanId = profile['id'] as String;

    // Step 2: Insert junction rows for categories
    if (categoryIds.isNotEmpty) {
      await _insertCategories(artisanId, categoryIds);
    }

    // Step 3: Insert junction rows for zones
    if (zoneIds.isNotEmpty) {
      await _insertZones(artisanId, zoneIds);
    }

    // Re-fetch to get complete profile with junction data
    return await getProfile(userId) ??
        ArtisanProfileModel.fromJson(profile);
  }

  /// Update an existing artisan profile.
  /// Only non-null fields are updated.
  Future<ArtisanProfileModel> updateProfile({
    required String artisanId,
    String? bio,
    int? yearsExperience,
    int? minDisplacementFee,
    List<String>? paymentMethods,
    List<String>? categoryIds,
    List<String>? zoneIds,
  }) async {
    // Build _set object with only non-null fields
    final setFields = <String, dynamic>{};
    if (bio != null) setFields['bio'] = bio;
    if (yearsExperience != null) {
      setFields['years_experience'] = yearsExperience;
    }
    if (minDisplacementFee != null) {
      setFields['min_displacement_fee'] = minDisplacementFee;
    }
    if (paymentMethods != null) setFields['payment_methods'] = paymentMethods;

    if (setFields.isNotEmpty) {
      const mutation = r'''
        mutation UpdateArtisanProfile(
          $artisanId: uuid!,
          $_set: artisan_profiles_set_input!
        ) {
          update_artisan_profiles_by_pk(
            pk_columns: { id: $artisanId },
            _set: $_set
          ) {
            id
          }
        }
      ''';

      await _graphql.request(
        mutation,
        variables: {
          'artisanId': artisanId,
          '_set': setFields,
        },
      );
    }

    // Update junction tables if categoryIds or zoneIds provided
    if (categoryIds != null) {
      await _replaceCategories(artisanId, categoryIds);
    }
    if (zoneIds != null) {
      await _replaceZones(artisanId, zoneIds);
    }

    // Re-fetch to get updated profile
    final profile = await _getProfileById(artisanId);
    if (profile == null) {
      throw NotFoundException('Artisan profile not found: $artisanId');
    }
    return profile;
  }

  /// Delete an artisan profile (cascade deletes junction rows).
  Future<void> deleteProfile(String artisanId) async {
    const mutation = r'''
      mutation DeleteArtisanProfile($artisanId: uuid!) {
        delete_artisan_profiles_by_pk(id: $artisanId) {
          id
        }
      }
    ''';

    await _graphql.request(
      mutation,
      variables: {'artisanId': artisanId},
    );
  }

  // --- Private helpers ---

  Future<void> _insertCategories(
    String artisanId,
    List<String> categoryIds,
  ) async {
    const mutation = r'''
      mutation InsertArtisanCategories(
        $categories: [artisan_profile_categories_insert_input!]!
      ) {
        insert_artisan_profile_categories(objects: $categories) {
          affected_rows
        }
      }
    ''';

    final objects = categoryIds
        .map((id) => {'artisan_id': artisanId, 'category_id': id})
        .toList();

    await _graphql.request(
      mutation,
      variables: {'categories': objects},
    );
  }

  Future<void> _insertZones(String artisanId, List<String> zoneIds) async {
    const mutation = r'''
      mutation InsertArtisanZones(
        $zones: [artisan_profile_zones_insert_input!]!
      ) {
        insert_artisan_profile_zones(objects: $zones) {
          affected_rows
        }
      }
    ''';

    final objects = zoneIds
        .map((id) => {'artisan_id': artisanId, 'zone_id': id})
        .toList();

    await _graphql.request(
      mutation,
      variables: {'zones': objects},
    );
  }

  Future<void> _replaceCategories(
    String artisanId,
    List<String> categoryIds,
  ) async {
    // Delete existing
    await _graphql.request(
      r'''
        mutation DeleteArtisanCategories($artisanId: uuid!) {
          delete_artisan_profile_categories(
            where: { artisan_id: { _eq: $artisanId } }
          ) {
            affected_rows
          }
        }
      ''',
      variables: {'artisanId': artisanId},
    );

    // Insert new
    if (categoryIds.isNotEmpty) {
      await _insertCategories(artisanId, categoryIds);
    }
  }

  Future<void> _replaceZones(String artisanId, List<String> zoneIds) async {
    // Delete existing
    await _graphql.request(
      r'''
        mutation DeleteArtisanZones($artisanId: uuid!) {
          delete_artisan_profile_zones(
            where: { artisan_id: { _eq: $artisanId } }
          ) {
            affected_rows
          }
        }
      ''',
      variables: {'artisanId': artisanId},
    );

    // Insert new
    if (zoneIds.isNotEmpty) {
      await _insertZones(artisanId, zoneIds);
    }
  }

  Future<ArtisanProfileModel?> _getProfileById(String artisanId) async {
    const query = r'''
      query GetArtisanProfileById($artisanId: uuid!) {
        artisan_profiles(where: { id: { _eq: $artisanId } }) {
          id
          user_id
          bio
          years_experience
          min_displacement_fee
          payment_methods
          is_verified
          is_verified_plus
          verification_status
          average_rating
          total_reviews
          total_completed_jobs
          artisan_profile_categories { category_id }
          artisan_profile_zones { zone_id }
          created_at
          updated_at
        }
      }
    ''';

    final data = await _graphql.request(
      query,
      variables: {'artisanId': artisanId},
    );

    final profiles = data['artisan_profiles'] as List<dynamic>?;
    if (profiles == null || profiles.isEmpty) return null;

    return ArtisanProfileModel.fromJson(
      profiles.first as Map<String, dynamic>,
    );
  }
}
