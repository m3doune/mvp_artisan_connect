import '../../../../core/errors/app_exception.dart';
import '../graphql_client.dart';
import '../../../models/artisan_search_result_model.dart';
import '../../../../domain/entities/search_filters.dart';

/// GraphQL datasource for artisan search queries.
///
/// Builds a dynamic query with all supported filters:
/// - Category slug (SRCH-01) via artisan_profile_categories junction
/// - Zone name (SRCH-02) via artisan_profile_zones junction
/// - Rating (SRCH-03): average_rating >= minRating
/// - Fee (SRCH-04): min_displacement_fee <= maxFee
/// - Full-text (SRCH-06): search_vector @@ plainto_tsquery('french', query)
///
/// Results ordered by artisan_search_score DESC, then average_rating DESC.
/// Paginated at 20 per page (SRCH-07) with limit/offset.
class SearchGraphqlDatasource {
  final GraphqlClient _graphql;

  SearchGraphqlDatasource(this._graphql);

  /// Search for artisans matching the given filters.
  Future<List<ArtisanSearchResultModel>> searchArtisans(
    SearchFilters filters,
  ) async {
    // Build WHERE conditions
    final whereClauses = <String>[];
    whereClauses.add('{ verification_status: { _eq: "approved" } }');

    if (filters.categorySlug != null && filters.categorySlug!.isNotEmpty) {
      whereClauses.add(
        '{ artisan_profile_categories: { category: { slug: { _eq: "${filters.categorySlug}" } } } }',
      );
    }

    if (filters.zoneName != null && filters.zoneName!.isNotEmpty) {
      whereClauses.add(
        '{ artisan_profile_zones: { zone: { name: { _eq: "${filters.zoneName}" } } } }',
      );
    }

    if (filters.minRating != null) {
      whereClauses.add(
        '{ average_rating: { _gte: ${filters.minRating} } }',
      );
    }

    if (filters.maxFee != null) {
      whereClauses.add(
        '{ min_displacement_fee: { _lte: ${filters.maxFee} } }',
      );
    }

    if (filters.query != null && filters.query!.isNotEmpty) {
      // Escape single quotes for Hasura
      final escapedQuery = filters.query!.replaceAll("'", "''");
      whereClauses.add(
        '{ search_vector: { _cast: { text: { _ilike: "%$escapedQuery%" } } } }',
      );
    }

    final whereClause = whereClauses.join(', ');
    final limit = filters.limit;
    final offset = filters.offset;

    final query = '''
      query SearchArtisans {
        artisan_profiles(
          limit: $limit
          offset: $offset
          order_by: [
            { artisan_search_score: desc },
            { average_rating: desc }
          ]
          where: { _and: [$whereClause] }
        ) {
          id
          user_id
          bio
          years_experience
          min_displacement_fee
          is_verified
          is_verified_plus
          average_rating
          total_reviews
          artisan_search_score
          profile {
            first_name
            last_name
            avatar_url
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
        }
      }
    ''';

    final data = await _graphql.request(query);
    final results = data['artisan_profiles'] as List<dynamic>?;
    if (results == null) return [];

    return results
        .map((e) =>
            ArtisanSearchResultModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
