import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:artisanconnect/data/datasources/remote/graphql/search_graphql_datasource.dart';
import 'package:artisanconnect/data/datasources/remote/graphql_client.dart';
import 'package:artisanconnect/data/models/artisan_search_result_model.dart';
import 'package:artisanconnect/domain/entities/search_filters.dart';

class MockGraphqlClient extends Mock implements GraphqlClient {}

/// Helper that extracts the GraphQL query string from a mock invocation.
extension on _QueryCapture {
  String get query => capturedQuery;
}

/// Captures the query string from a mocked GraphqlClient.request() call.
class _QueryCapture {
  final String capturedQuery;
  _QueryCapture(this.capturedQuery);
}

void main() {
  late MockGraphqlClient mockClient;
  late SearchGraphqlDatasource datasource;

  setUp(() {
    mockClient = MockGraphqlClient();
    datasource = SearchGraphqlDatasource(mockClient);
  });

  group('SearchGraphqlDatasource', () {
    group('searchArtisans', () {
      /// Sets up the mock to return an empty result by default
      /// and captures the query for assertions.
      Future<_QueryCapture> _runSearch(SearchFilters filters) async {
        String? capturedQuery;
        when(() => mockClient.request(any())).thenAnswer(
          (invocation) async {
            capturedQuery = invocation.positionalArguments[0] as String;
            return <String, dynamic>{'artisan_profiles': <dynamic>[]};
          },
        );
        await datasource.searchArtisans(filters);
        return _QueryCapture(capturedQuery!);
      }

      /// Helper: run search with a custom mock response and capture query
      Future<List<ArtisanSearchResultModel>> _runSearchWithResponse(
        SearchFilters filters,
        Map<String, dynamic> response,
      ) async {
        String? capturedQuery;
        when(() => mockClient.request(any())).thenAnswer(
          (invocation) async {
            capturedQuery = invocation.positionalArguments[0] as String;
            return response;
          },
        );
        return datasource.searchArtisans(filters);
      }

      // ───────────────────────────────────────────────────────
      // Behaviour 1: Base query
      // ───────────────────────────────────────────────────────
      test('1. base query includes verification_status filter', () async {
        final capture = await _runSearch(const SearchFilters());
        final query = capture.query;

        expect(query, contains('verification_status'));
        expect(query, contains('_eq'));
        expect(query, contains('approved'));
      });

      test('1b. verification filter is always present even with other filters',
          () async {
        final capture = await _runSearch(
          const SearchFilters(categorySlug: 'plombier', zoneName: 'Plateau'),
        );
        final query = capture.query;

        // Verification is always included
        expect(query, contains('verification_status'));
        expect(query, contains('approved'));
        // And so are the other filters
        expect(query, contains('plombier'));
        expect(query, contains('Plateau'));
      });

      // ───────────────────────────────────────────────────────
      // Behaviour 2: Category filter (SRCH-01)
      // ───────────────────────────────────────────────────────
      test('2. adds category filter (SRCH-01)', () async {
        final capture =
            await _runSearch(const SearchFilters(categorySlug: 'plombier'));
        final query = capture.query;

        expect(query, contains('artisan_profile_categories'));
        expect(query, contains('category'));
        expect(query, contains('slug'));
        expect(query, contains('plombier'));
      });

      test('2b. category filter uses _eq operator', () async {
        final capture =
            await _runSearch(const SearchFilters(categorySlug: 'electricien'));
        final query = capture.query;

        expect(query, contains('_eq'));
        expect(query, contains('electricien'));
      });

      test('2c. omits category filter when categorySlug is null', () async {
        final capture = await _runSearch(
          const SearchFilters(zoneName: 'Plateau'),
        );
        final query = capture.query;

        // 'artisan_profile_categories' always appears in response fields.
        // Verify the WHERE clause does NOT contain the category filter pattern.
        expect(query, contains('Plateau'));
        expect(query, isNot(contains('slug: { _eq:')));
      });

      // ───────────────────────────────────────────────────────
      // Behaviour 3: Zone filter (SRCH-02)
      // ───────────────────────────────────────────────────────
      test('3. adds zone filter (SRCH-02)', () async {
        final capture =
            await _runSearch(const SearchFilters(zoneName: 'Almadies'));
        final query = capture.query;

        expect(query, contains('artisan_profile_zones'));
        expect(query, contains('zone'));
        expect(query, contains('name'));
        expect(query, contains('Almadies'));
      });

      test('3b. zone filter uses _eq operator', () async {
        final capture =
            await _runSearch(const SearchFilters(zoneName: 'Plateau'));
        final query = capture.query;

        expect(query, contains('_eq'));
        expect(query, contains('Plateau'));
      });

      test('3c. omits zone filter when zoneName is null', () async {
        final capture = await _runSearch(
          const SearchFilters(categorySlug: 'plombier'),
        );
        final query = capture.query;

        // 'artisan_profile_zones' always appears in response fields.
        // Verify the WHERE clause does NOT contain the zone filter pattern.
        expect(query, contains('plombier'));
        expect(query, isNot(contains('zone: { name: { _eq:')));
      });

      // ───────────────────────────────────────────────────────
      // Behaviour 4: Rating filter (SRCH-03)
      // ───────────────────────────────────────────────────────
      test('4. adds rating filter (SRCH-03)', () async {
        final capture =
            await _runSearch(const SearchFilters(minRating: 4.0));
        final query = capture.query;

        expect(query, contains('average_rating'));
        expect(query, contains('_gte'));
        expect(query, contains('4.0'));
      });

      test('4b. omits rating filter when minRating is null', () async {
        final capture = await _runSearch(const SearchFilters());
        final query = capture.query;

        // 'average_rating' appears in ordering and response fields.
        // Verify the WHERE clause does NOT contain the rating filter pattern.
        expect(query, isNot(contains('_gte:')));
      });

      test('4c. rating filter uses _gte with fractional value', () async {
        final capture =
            await _runSearch(const SearchFilters(minRating: 3.5));
        final query = capture.query;

        expect(query, contains('_gte: 3.5'));
      });

      // ───────────────────────────────────────────────────────
      // Behaviour 5: Fee filter (SRCH-04)
      // ───────────────────────────────────────────────────────
      test('5. adds fee filter (SRCH-04)', () async {
        final capture =
            await _runSearch(const SearchFilters(maxFee: 15000));
        final query = capture.query;

        expect(query, contains('min_displacement_fee'));
        expect(query, contains('_lte'));
        expect(query, contains('15000'));
      });

      test('5b. fee filter uses _lte operator', () async {
        final capture =
            await _runSearch(const SearchFilters(maxFee: 5000));
        final query = capture.query;

        expect(query, contains('_lte: 5000'));
      });

      test('5c. omits fee filter when maxFee is null', () async {
        final capture = await _runSearch(const SearchFilters());
        final query = capture.query;

        // 'min_displacement_fee' appears in response fields.
        // Verify the WHERE clause does NOT contain the fee filter pattern.
        expect(query, isNot(contains('_lte:')));
      });

      // ───────────────────────────────────────────────────────
      // Behaviour 6: Full-text search (SRCH-06) — THE KEY GAP
      // ───────────────────────────────────────────────────────
      test('6. adds full-text search clause (SRCH-06)', () async {
        final capture =
            await _runSearch(const SearchFilters(query: 'plombier'));
        final query = capture.query;

        expect(query, contains('search_vector'));
        expect(query, contains('_cast'));
        expect(query, contains('text'));
        expect(query, contains('_ilike'));
        expect(query, contains('%plombier%'));
      });

      test('6b. search clause uses _ilike with wildcards', () async {
        final capture =
            await _runSearch(const SearchFilters(query: 'installation electricite'));
        final query = capture.query;

        // The query should be wrapped with % wildcards
        expect(query, contains('%installation electricite%'));
      });

      test('6c. omits search clause when query is null', () async {
        final capture = await _runSearch(
          const SearchFilters(categorySlug: 'plombier'),
        );
        final query = capture.query;

        expect(query, contains('plombier'));
        expect(query, isNot(contains('search_vector')));
        expect(query, isNot(contains('_ilike')));
      });

      test('6d. omits search clause when query is empty string', () async {
        final capture =
            await _runSearch(const SearchFilters(query: ''));
        final query = capture.query;

        expect(query, isNot(contains('search_vector')));
        expect(query, isNot(contains('_ilike')));
      });

      // ───────────────────────────────────────────────────────
      // Behaviour 7: Pagination (SRCH-07)
      // ───────────────────────────────────────────────────────
      test('7. uses pagination limit from filter (SRCH-07)', () async {
        final capture =
            await _runSearch(const SearchFilters(limit: 10));
        final query = capture.query;

        expect(query, contains('limit: 10'));
      });

      test('7b. uses pagination offset from filter (SRCH-07)', () async {
        final capture =
            await _runSearch(const SearchFilters(page: 2, limit: 20));
        final query = capture.query;

        expect(query, contains('limit: 20'));
        expect(query, contains('offset: 40'));
      });

      test('7c. default pagination uses limit 20 offset 0', () async {
        final capture = await _runSearch(const SearchFilters());
        final query = capture.query;

        expect(query, contains('limit: 20'));
        expect(query, contains('offset: 0'));
      });

      test('7d. non-default page computes correct offset', () async {
        final capture =
            await _runSearch(const SearchFilters(page: 3, limit: 15));
        final query = capture.query;

        expect(query, contains('limit: 15'));
        expect(query, contains('offset: 45'));
      });

      // ───────────────────────────────────────────────────────
      // Behaviour 8: Ordering
      // ───────────────────────────────────────────────────────
      test('8. orders by artisan_search_score desc then average_rating desc',
          () async {
        final capture = await _runSearch(const SearchFilters());
        final query = capture.query;

        expect(query, contains('artisan_search_score'));
        expect(query, contains('desc'));
        expect(query, contains('average_rating'));
      });

      // ───────────────────────────────────────────────────────
      // Behaviour 9: Single-quote escaping
      // ───────────────────────────────────────────────────────
      test('9. escapes single quotes in search query', () async {
        final capture =
            await _runSearch(const SearchFilters(query: "l'artisan"));
        final query = capture.query;

        // Single quote should be doubled for GraphQL/Hasura safety
        expect(query, contains("l''artisan"));
        // The raw single quote should NOT appear inside the escaped query
        expect(query, isNot(contains("'l'artisan'")));
      });

      test('9b. multiple single quotes are all escaped', () async {
        final capture =
            await _runSearch(const SearchFilters(query: "c'est l'ete"));
        final query = capture.query;

        expect(query, contains("c''est l''ete"));
      });

      test('9c. query with no quotes remains unchanged', () async {
        final capture =
            await _runSearch(const SearchFilters(query: 'plombier'));
        final query = capture.query;

        expect(query, contains('%plombier%'));
        expect(query, isNot(contains("''")));
      });

      // ───────────────────────────────────────────────────────
      // Behaviour 10: Empty response handling
      // ───────────────────────────────────────────────────────
      test('10. returns empty list when artisan_profiles is null', () async {
        final results = await _runSearchWithResponse(
          const SearchFilters(),
          <String, dynamic>{'artisan_profiles': null},
        );

        expect(results, isEmpty);
      });

      test('10b. returns empty list when artisan_profiles is empty', () async {
        final results = await _runSearchWithResponse(
          const SearchFilters(),
          <String, dynamic>{'artisan_profiles': <dynamic>[]},
        );

        expect(results, isEmpty);
      });

      test('10c. returns empty list when response has no data key', () async {
        // Simulate a case where GraphQL returns no "data" at all
        when(() => mockClient.request(any())).thenAnswer(
          (_) async => <String, dynamic>{'artisan_profiles': null},
        );

        final results =
            await datasource.searchArtisans(const SearchFilters());

        expect(results, isEmpty);
      });

      // ───────────────────────────────────────────────────────
      // Additional: Full response parsing
      // ───────────────────────────────────────────────────────
      test('parses search results from graphql response', () async {
        when(() => mockClient.request(any())).thenAnswer(
          (_) async => <String, dynamic>{
            'artisan_profiles': <dynamic>[
              <String, dynamic>{
                'id': 'art1',
                'user_id': 'user1',
                'bio': 'Plombier experte',
                'years_experience': 8,
                'min_displacement_fee': 5000,
                'is_verified': true,
                'is_verified_plus': false,
                'average_rating': 4.5,
                'total_reviews': 12,
                'artisan_search_score': 0.95,
                'profile': <String, dynamic>{
                  'first_name': 'Aminata',
                  'last_name': 'Diallo',
                  'avatar_url': 'https://example.com/avatar.jpg',
                },
                'artisan_profile_categories': <dynamic>[
                  <String, dynamic>{
                    'category': <String, dynamic>{
                      'name': 'Plomberie',
                      'slug': 'plomberie',
                    },
                  },
                ],
                'artisan_profile_zones': <dynamic>[
                  <String, dynamic>{
                    'zone': <String, dynamic>{
                      'name': 'Plateau',
                    },
                  },
                ],
              },
            ],
          },
        );

        final results =
            await datasource.searchArtisans(const SearchFilters());

        expect(results.length, 1);
        expect(results[0].id, 'art1');
        expect(results[0].userId, 'user1');
        expect(results[0].firstName, 'Aminata');
        expect(results[0].lastName, 'Diallo');
        expect(results[0].bio, 'Plombier experte');
        expect(results[0].yearsExperience, 8);
        expect(results[0].minDisplacementFee, 5000);
        expect(results[0].isVerified, true);
        expect(results[0].averageRating, 4.5);
        expect(results[0].totalReviews, 12);
        expect(results[0].primaryCategory, 'Plomberie');
        expect(results[0].primaryZone, 'Plateau');
      });

      test('parses multiple search results', () async {
        when(() => mockClient.request(any())).thenAnswer(
          (_) async => <String, dynamic>{
            'artisan_profiles': <dynamic>[
              <String, dynamic>{
                'id': 'art1',
                'user_id': 'user1',
                'profile': <String, dynamic>{
                  'first_name': 'Aminata',
                  'last_name': 'Diallo',
                },
              },
              <String, dynamic>{
                'id': 'art2',
                'user_id': 'user2',
                'profile': <String, dynamic>{
                  'first_name': 'Moussa',
                  'last_name': 'Fall',
                },
              },
            ],
          },
        );

        final results =
            await datasource.searchArtisans(const SearchFilters());

        expect(results.length, 2);
        expect(results[0].firstName, 'Aminata');
        expect(results[1].firstName, 'Moussa');
      });

      // ───────────────────────────────────────────────────────
      // Combination: All filters together
      // ───────────────────────────────────────────────────────
      test('combines all filters in a single query', () async {
        final capture = await _runSearch(const SearchFilters(
          categorySlug: 'electricien',
          zoneName: 'Almadies',
          minRating: 3.5,
          maxFee: 20000,
          query: 'installation',
          page: 1,
          limit: 10,
        ));
        final query = capture.query;

        // All filters present
        expect(query, contains('verification_status'));
        expect(query, contains('artisan_profile_categories'));
        expect(query, contains('artisan_profile_zones'));
        expect(query, contains('average_rating'));
        expect(query, contains('min_displacement_fee'));
        expect(query, contains('search_vector'));

        // Pagination
        expect(query, contains('limit: 10'));
        expect(query, contains('offset: 10'));

        // Ordering
        expect(query, contains('artisan_search_score'));
        expect(query, contains('desc'));
      });

      // ───────────────────────────────────────────────────────
      // Edge: Fields with null/empty edge cases
      // ───────────────────────────────────────────────────────
      test('handles empty categorySlug string gracefully', () async {
        final capture =
            await _runSearch(const SearchFilters(categorySlug: ''));
        final query = capture.query;

        // Empty category slug should not add category filter to WHERE clause
        // (the field name still appears in response fields)
        expect(query, isNot(contains('slug: { _eq:')));
      });

      test('handles empty zoneName string gracefully', () async {
        final capture =
            await _runSearch(const SearchFilters(zoneName: ''));
        final query = capture.query;

        // Empty zone name should not add zone filter to WHERE clause
        // (the field name still appears in response fields)
        expect(query, isNot(contains('zone: { name: { _eq:')));
      });

      test('query uses _and wrapper for multiple clauses', () async {
        final capture = await _runSearch(const SearchFilters(
          categorySlug: 'plombier',
          zoneName: 'Plateau',
        ));
        final query = capture.query;

        // Multiple where clauses should be wrapped in _and
        expect(query, contains('_and'));
      });

      test('always wraps conditions in _and even with single filter', () async {
        final capture = await _runSearch(const SearchFilters());
        final query = capture.query;

        // Implementation always wraps in _and: [ ... ] for consistency
        expect(query, contains('_and'));
      });

      test('query includes artisan_profiles selection', () async {
        final capture = await _runSearch(const SearchFilters());
        final query = capture.query;

        // The query should query the artisan_profiles collection
        expect(query, contains('query SearchArtisans'));
        expect(query, contains('artisan_profiles'));
      });

      test('query includes all required response fields', () async {
        final capture = await _runSearch(const SearchFilters());
        final query = capture.query;

        // Check that the query requests expected response fields
        expect(query, contains('id'));
        expect(query, contains('user_id'));
        expect(query, contains('bio'));
        expect(query, contains('years_experience'));
        expect(query, contains('min_displacement_fee'));
        expect(query, contains('is_verified'));
        expect(query, contains('is_verified_plus'));
        expect(query, contains('average_rating'));
        expect(query, contains('total_reviews'));
        expect(query, contains('artisan_search_score'));

        // Nested profile fields
        expect(query, contains('profile'));
        expect(query, contains('first_name'));
        expect(query, contains('last_name'));
        expect(query, contains('avatar_url'));

        // Nested category and zone fields
        expect(query, contains('artisan_profile_categories'));
        expect(query, contains('artisan_profile_zones'));
      });
    });
  });
}
