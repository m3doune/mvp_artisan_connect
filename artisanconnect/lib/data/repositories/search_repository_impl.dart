import '../../domain/entities/artisan_search_result.dart';
import '../../domain/entities/search_filters.dart';
import '../../domain/repositories/search_repository.dart';
import '../datasources/remote/graphql/search_graphql_datasource.dart';

/// Implementation of SearchRepository using GraphQL datasource.
///
/// Delegates the search query to SearchGraphqlDatasource which builds
/// the appropriate GraphQL query with filters, ordering, and pagination.
class SearchRepositoryImpl implements SearchRepository {
  final SearchGraphqlDatasource _datasource;

  SearchRepositoryImpl({required SearchGraphqlDatasource datasource})
      : _datasource = datasource;

  @override
  Future<List<ArtisanSearchResult>> searchArtisans(
    SearchFilters filters,
  ) async {
    final models = await _datasource.searchArtisans(filters);
    return models.map((m) => m.toDomain()).toList();
  }
}
