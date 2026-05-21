import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/remote/graphql/search_graphql_datasource.dart';
import '../data/datasources/remote/graphql/static_data_graphql_datasource.dart';
import '../data/datasources/remote/graphql_client.dart';
import '../data/repositories/search_repository_impl.dart';
import '../data/repositories/static_data_repository_impl.dart';
import '../domain/repositories/search_repository.dart';
import '../domain/repositories/static_data_repository.dart';
import '../services/isar_service.dart';
import 'providers.dart';

/// Search GraphQL datasource provider.
final searchGraphqlDatasourceProvider =
    Provider<SearchGraphqlDatasource>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return SearchGraphqlDatasource(GraphqlClient(nhost: nhost));
});

/// Search repository provider — wires datasource to implementation.
final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  final datasource = ref.watch(searchGraphqlDatasourceProvider);
  return SearchRepositoryImpl(datasource: datasource);
});

/// Static data GraphQL datasource provider.
final staticDataGraphqlDatasourceProvider =
    Provider<StaticDataGraphqlDatasource>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return StaticDataGraphqlDatasource(GraphqlClient(nhost: nhost));
});

/// Static data repository provider.
final staticDataRepositoryProvider = Provider<StaticDataRepository>((ref) {
  final datasource = ref.watch(staticDataGraphqlDatasourceProvider);
  final isarService = ref.watch(isarServiceProvider);
  return StaticDataRepositoryImpl(
    graphqlDatasource: datasource,
    isarService: isarService,
  );
});
