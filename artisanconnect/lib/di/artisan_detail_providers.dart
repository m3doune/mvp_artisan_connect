import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/graphql/artisan_detail_datasource.dart';
import '../../data/repositories/artisan_detail_repository_impl.dart';
import '../../domain/repositories/artisan_detail_repository.dart';
import 'providers.dart';

/// Artisan detail GraphQL datasource provider.
final artisanDetailDatasourceProvider =
    Provider<ArtisanDetailDatasource>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return ArtisanDetailDatasource(nhost);
});

/// Artisan detail repository provider — wires datasource to implementation.
final artisanDetailRepositoryProvider = Provider<ArtisanDetailRepository>((ref) {
  final datasource = ref.watch(artisanDetailDatasourceProvider);
  return ArtisanDetailRepositoryImpl(datasource: datasource);
});
