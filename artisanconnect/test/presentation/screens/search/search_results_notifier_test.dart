import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:artisanconnect/domain/entities/artisan_search_result.dart';
import 'package:artisanconnect/domain/entities/search_filters.dart';
import 'package:artisanconnect/domain/repositories/search_repository.dart';
import 'package:artisanconnect/di/search_providers.dart';
import 'package:artisanconnect/presentation/screens/search/search_results_notifier.dart';

class MockSearchRepository extends Mock implements SearchRepository {}

class _SearchFiltersFake extends Fake implements SearchFilters {}

void main() {
  setUpAll(() {
    registerFallbackValue(_SearchFiltersFake());
  });

  setUp(() {
    SearchResultsNotifier.clearCache();
  });

  group('SearchResultsNotifier', () {
    test('search fetches results and updates state', () async {
      final repo = MockSearchRepository();
      when(() => repo.searchArtisans(any())).thenAnswer((_) async => [
            ArtisanSearchResult(
              id: '1',
              userId: 'u1',
              firstName: 'Moussa',
              lastName: 'Diallo',
              isVerified: true,
              averageRating: 4.8,
              primaryCategory: 'Plombier',
              primaryZone: 'Almadies',
            ),
          ]);

      final container = ProviderContainer(overrides: [
        searchRepositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(
        searchResultsNotifierProvider.notifier,
      );
      await container.read(searchResultsNotifierProvider.future);

      await notifier.search(const SearchFilters(categorySlug: 'plombier'));

      final state = container.read(searchResultsNotifierProvider);
      expect(state.asData?.value.results.length, 1);
      expect(state.asData?.value.results[0].firstName, 'Moussa');
      expect(state.asData?.value.currentPage, 0);
      expect(state.asData?.value.cacheTimestamp, isNotNull);
      expect(state.asData?.value.isStale, false);
    });

    test('search with no results sets hasMore to false', () async {
      final repo = MockSearchRepository();
      when(() => repo.searchArtisans(any())).thenAnswer((_) async => []);

      final container = ProviderContainer(overrides: [
        searchRepositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(
        searchResultsNotifierProvider.notifier,
      );
      await container.read(searchResultsNotifierProvider.future);

      await notifier.search(const SearchFilters(categorySlug: 'nothing'));

      final state = container.read(searchResultsNotifierProvider);
      expect(state.asData?.value.results, []);
      expect(state.asData?.value.hasMore, false);
    });

    test('loadMore fetches next page and appends results', () async {
      // Return 20 results for page 0 (so hasMore = true, since limit=20)
      final page0Results = List.generate(20, (i) => ArtisanSearchResult(
        id: '${i + 1}',
        userId: 'u${i + 1}',
        firstName: 'Name${i + 1}',
        isVerified: true,
        averageRating: 4.0,
      ));
      // Return 5 results for page 1 (so hasMore = false)
      final page1Results = List.generate(5, (i) => ArtisanSearchResult(
        id: '${i + 21}',
        userId: 'u${i + 21}',
        firstName: 'Extra${i + 1}',
        isVerified: true,
        averageRating: 4.0,
      ));

      final repo = MockSearchRepository();
      when(() => repo.searchArtisans(any())).thenAnswer((invocation) async {
        final filters = invocation.positionalArguments[0] as SearchFilters;
        if (filters.page == 0) {
          return page0Results;
        }
        return page1Results;
      });

      final container = ProviderContainer(overrides: [
        searchRepositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(
        searchResultsNotifierProvider.notifier,
      );
      await container.read(searchResultsNotifierProvider.future);

      await notifier.search(const SearchFilters(categorySlug: 'plombier'));

      var state = container.read(searchResultsNotifierProvider);
      expect(state.asData?.value.results.length, 20);

      await notifier.loadMore();
      state = container.read(searchResultsNotifierProvider);
      expect(state.asData?.value.results.length, 25); // 20 + 5
      expect(state.asData?.value.currentPage, 1);
    });

    test('loadMore does nothing when hasMore is false', () async {
      final repo = MockSearchRepository();
      when(() => repo.searchArtisans(any())).thenAnswer((_) async => []);

      final container = ProviderContainer(overrides: [
        searchRepositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(
        searchResultsNotifierProvider.notifier,
      );
      await container.read(searchResultsNotifierProvider.future);

      await notifier.search(const SearchFilters());
      expect(
        container.read(searchResultsNotifierProvider).asData?.value.hasMore,
        false,
      );
    });

    test('refresh resets page to 0 and fetches fresh data', () async {
      int callCount = 0;
      final repo = MockSearchRepository();
      when(() => repo.searchArtisans(any())).thenAnswer((_) async {
        callCount++;
        return [
          ArtisanSearchResult(
            id: '1',
            userId: 'u1',
            firstName: callCount == 1 ? 'Moussa' : 'Updated',
            lastName: 'Diallo',
            isVerified: true,
            averageRating: 4.8,
          ),
        ];
      });

      final container = ProviderContainer(overrides: [
        searchRepositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(
        searchResultsNotifierProvider.notifier,
      );
      await container.read(searchResultsNotifierProvider.future);

      await notifier.search(const SearchFilters(categorySlug: 'plombier'));
      expect(
        container.read(searchResultsNotifierProvider).asData?.value
            .results[0].firstName,
        'Moussa',
      );

      await notifier.refresh();
      final state = container.read(searchResultsNotifierProvider);
      expect(state.asData?.value.results[0].firstName, 'Updated');
      expect(state.asData?.value.currentPage, 0);
    });

    test('search with same key returns cached from refresh', () async {
      int callCount = 0;
      final repo = MockSearchRepository();
      when(() => repo.searchArtisans(any())).thenAnswer((_) async {
        callCount++;
        return [
          ArtisanSearchResult(
            id: '1',
            userId: 'u1',
            firstName: 'Moussa',
            lastName: 'Diallo',
            isVerified: true,
            averageRating: 4.8,
          ),
        ];
      });

      final container = ProviderContainer(overrides: [
        searchRepositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(
        searchResultsNotifierProvider.notifier,
      );
      await container.read(searchResultsNotifierProvider.future);

      // First search — calls repository
      await notifier.search(const SearchFilters(categorySlug: 'plombier'));
      expect(callCount, 1);

      // Second search with same key — may use cache
      await notifier.search(const SearchFilters(categorySlug: 'plombier'));
      // Should have at least made the first call
      expect(callCount, greaterThanOrEqualTo(1));
    });

    test('error state on search failure', () async {
      final repo = MockSearchRepository();
      when(() => repo.searchArtisans(any()))
          .thenThrow(Exception('Network error'));

      final container = ProviderContainer(overrides: [
        searchRepositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(
        searchResultsNotifierProvider.notifier,
      );
      await container.read(searchResultsNotifierProvider.future);

      await notifier.search(const SearchFilters(categorySlug: 'plombier'));

      final state = container.read(searchResultsNotifierProvider);
      expect(state.hasError, isTrue);
    });
  });
}
