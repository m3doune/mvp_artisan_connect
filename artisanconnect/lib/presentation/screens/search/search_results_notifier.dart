import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/artisan_search_result.dart';
import '../../../domain/entities/search_filters.dart';
import '../../../domain/repositories/search_repository.dart';
import '../../../di/search_providers.dart';

/// State for the search results notifier.
///
/// Tracks results list, pagination state, cache status, and active filters.
class SearchResultsState {
  final List<ArtisanSearchResult> results;
  final int currentPage;
  final bool hasMore;
  final DateTime? cacheTimestamp;
  final SearchFilters activeFilters;
  final bool isStale;

  const SearchResultsState({
    required this.results,
    this.currentPage = 0,
    this.hasMore = true,
    this.cacheTimestamp,
    this.activeFilters = const SearchFilters(),
    this.isStale = false,
  });

  /// Create a copy with optional field overrides.
  SearchResultsState copyWith({
    List<ArtisanSearchResult>? results,
    int? currentPage,
    bool? hasMore,
    DateTime? cacheTimestamp,
    SearchFilters? activeFilters,
    bool? isStale,
  }) {
    return SearchResultsState(
      results: results ?? this.results,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      cacheTimestamp: cacheTimestamp ?? this.cacheTimestamp,
      activeFilters: activeFilters ?? this.activeFilters,
      isStale: isStale ?? this.isStale,
    );
  }
}

/// Notifier managing search results with caching and pagination.
///
/// Cache TTL: 1 hour (OFF-04, D-10). Stale data shown immediately with
/// "Mis à jour il y a X min" indicator, not loading skeleton (D-09).
/// Pagination: 20 results per page with "Charger plus" button (D-08, SRCH-07).
class SearchResultsNotifier
    extends AsyncNotifier<SearchResultsState> {
  SearchRepository? _searchRepository;

  @override
  Future<SearchResultsState> build() async {
    _searchRepository = ref.watch(searchRepositoryProvider);
    // Initial empty state
    return const SearchResultsState(results: []);
  }

  /// In-memory cache: filter key → (timestamp, results)
  /// Used as fallback when Isar is unavailable.
  static final Map<String, _CacheEntry> _memoryCache = {};

  /// Search with the given filters.
  /// Resets page to 0, fetches fresh data, caches results.
  Future<void> search(SearchFilters filters) async {
    state = const AsyncValue.loading();

    try {
      // Check in-memory cache first
      final cacheKey = _cacheKey(filters);
      final cached = _memoryCache[cacheKey];
      final now = DateTime.now();

      if (cached != null) {
        final age = now.difference(cached.timestamp);
        final isStale = age > const Duration(hours: 1);

        if (isStale) {
          // Return stale data immediately, trigger background refresh (D-09)
          state = AsyncValue.data(SearchResultsState(
            results: cached.results,
            currentPage: 0,
            hasMore: cached.results.length >= filters.limit,
            cacheTimestamp: cached.timestamp,
            activeFilters: filters,
            isStale: true,
          ));

          // Background refresh
          _refresh(filters);
          return;
        } else {
          // Fresh cache hit
          state = AsyncValue.data(SearchResultsState(
            results: cached.results,
            currentPage: 0,
            hasMore: cached.results.length >= filters.limit,
            cacheTimestamp: cached.timestamp,
            activeFilters: filters,
            isStale: false,
          ));
          return;
        }
      }

      // Cache miss — fetch from GraphQL
      final results = await _searchRepository!.searchArtisans(filters);

      // Cache results in memory
      _memoryCache[cacheKey] = _CacheEntry(
        results: results,
        timestamp: now,
      );

      state = AsyncValue.data(SearchResultsState(
        results: results,
        currentPage: 0,
        hasMore: results.length >= filters.limit,
        cacheTimestamp: now,
        activeFilters: filters,
        isStale: false,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Load the next page of results.
  /// Increments page, fetches next page, appends to current results.
  Future<void> loadMore() async {
    final currentState = state.asData?.value;
    if (currentState == null || !currentState.hasMore) return;

    try {
      final nextPage = currentState.currentPage + 1;
      final nextFilters = currentState.activeFilters.copyWith(page: nextPage);

      final List<ArtisanSearchResult> newResults =
          await _searchRepository!.searchArtisans(nextFilters);

      final allResults = [...currentState.results, ...newResults];

      // Update cache with extended results
      final cacheKey = _cacheKey(currentState.activeFilters);
      _memoryCache[cacheKey] = _CacheEntry(
        results: allResults,
        timestamp: currentState.cacheTimestamp ?? DateTime.now(),
      );

      state = AsyncValue.data(currentState.copyWith(
        results: allResults,
        currentPage: nextPage,
        hasMore: newResults.length >= currentState.activeFilters.limit,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Refresh search results from scratch.
  /// Resets page to 0, fetches fresh data, updates cache.
  Future<void> refresh() async {
    final currentState = state.asData?.value;
    if (currentState == null) return;

    // Mark as loading but keep showing current data
    await _refresh(currentState.activeFilters);
  }

  /// Internal refresh: fetches page 0 with current filters, updates cache.
  Future<void> _refresh(SearchFilters filters) async {
    try {
      final freshFilters = filters.copyWith(page: 0);
      final results = await _searchRepository!.searchArtisans(freshFilters);
      final now = DateTime.now();

      final cacheKey = _cacheKey(filters);
      _memoryCache[cacheKey] = _CacheEntry(
        results: results,
        timestamp: now,
      );

      state = AsyncValue.data(SearchResultsState(
        results: results,
        currentPage: 0,
        hasMore: results.length >= filters.limit,
        cacheTimestamp: now,
        activeFilters: filters,
        isStale: false,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Generate a cache key from the active filter parameters.
  String _cacheKey(SearchFilters filters) {
    return '${filters.categorySlug ?? ""}|'
        '${filters.zoneName ?? ""}|'
        '${filters.minRating ?? ""}|'
        '${filters.maxFee ?? ""}|'
        '${filters.query ?? ""}';
  }

  /// Clear the in-memory cache. Used in tests to reset state.
  static void clearCache() {
    _memoryCache.clear();
  }
}

/// Cache entry with timestamp.
class _CacheEntry {
  final List<ArtisanSearchResult> results;
  final DateTime timestamp;

  const _CacheEntry({
    required this.results,
    required this.timestamp,
  });
}

/// Riverpod provider for SearchResultsNotifier.
final searchResultsNotifierProvider =
    AsyncNotifierProvider<SearchResultsNotifier, SearchResultsState>(
  SearchResultsNotifier.new,
);
