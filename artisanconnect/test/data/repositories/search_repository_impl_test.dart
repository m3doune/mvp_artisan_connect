import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:artisanconnect/data/datasources/remote/graphql/search_graphql_datasource.dart';
import 'package:artisanconnect/data/models/artisan_search_result_model.dart';
import 'package:artisanconnect/data/repositories/search_repository_impl.dart';
import 'package:artisanconnect/domain/entities/search_filters.dart';

class MockSearchGraphqlDatasource extends Mock
    implements SearchGraphqlDatasource {}

class _SearchFiltersFake extends Fake implements SearchFilters {}

void main() {
  setUpAll(() {
    registerFallbackValue(_SearchFiltersFake());
  });
  late MockSearchGraphqlDatasource mockDatasource;
  late SearchRepositoryImpl repository;

  setUp(() {
    mockDatasource = MockSearchGraphqlDatasource();
    repository = SearchRepositoryImpl(datasource: mockDatasource);
  });

  group('searchArtisans', () {
    test('returns results from datasource', () async {
      final filters = SearchFilters(
        categorySlug: 'plombier',
        zoneName: 'Plateau',
      );

      when(() => mockDatasource.searchArtisans(filters))
          .thenAnswer((_) async => [
        ArtisanSearchResultModel(
          id: '1',
          userId: 'u1',
          firstName: 'Test',
          lastName: 'User',
          averageRating: 4.5,
          isVerified: true,
          isVerifiedPlus: false,
        ),
      ]);

      final results = await repository.searchArtisans(filters);

      expect(results.length, 1);
      expect(results[0].firstName, 'Test');
      expect(results[0].relevanceScore, closeTo(2.55, 0.001));
    });

    test('returns empty list when datasource returns empty', () async {
      final filters = SearchFilters(query: 'plombier');

      when(() => mockDatasource.searchArtisans(filters))
          .thenAnswer((_) async => []);

      final results = await repository.searchArtisans(filters);

      expect(results, isEmpty);
    });

    test('passes filters to datasource and returns results', () async {
      const filters = SearchFilters(
        categorySlug: 'electricien',
        zoneName: 'Almadies',
        minRating: 4.0,
        maxFee: 15000,
        query: 'installation',
        page: 2,
        limit: 10,
      );

      when(() => mockDatasource.searchArtisans(any()))
          .thenAnswer((_) async => []);

      final results = await repository.searchArtisans(filters);

      expect(results, isEmpty);
      verify(() => mockDatasource.searchArtisans(
        any(that: isA<SearchFilters>()),
      )).called(1);
    });
  });
}
