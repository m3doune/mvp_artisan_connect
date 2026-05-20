import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/graphql/artisan_graphql_datasource.dart';
import '../../data/repositories/artisan_repository_impl.dart';
import '../../domain/repositories/artisan_repository.dart';
import 'providers.dart';

/// Artisan GraphQL datasource provider.
final artisanGraphqlDatasourceProvider =
    Provider<ArtisanGraphqlDatasource>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return ArtisanGraphqlDatasource(nhost);
});

/// Artisan repository provider — wires datasource to implementation.
final artisanRepositoryProvider = Provider<ArtisanRepository>((ref) {
  final datasource = ref.watch(artisanGraphqlDatasourceProvider);
  return ArtisanRepositoryImpl(datasource: datasource);
});
