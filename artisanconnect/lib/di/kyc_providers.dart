import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/graphql/kyc_graphql_datasource.dart';
import '../../data/repositories/kyc_repository_impl.dart';
import '../../domain/repositories/kyc_repository.dart';
import 'providers.dart';
import 'storage_providers.dart';

/// KYC GraphQL datasource provider.
final kycGraphqlDatasourceProvider = Provider<KycGraphqlDatasource>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return KycGraphqlDatasource(nhost);
});

/// KYC repository provider — wires both GraphQL and Storage datasources.
final kycRepositoryProvider = Provider<KycRepository>((ref) {
  final graphqlDatasource = ref.watch(kycGraphqlDatasourceProvider);
  final storageDatasource = ref.watch(nhostStorageProvider);
  return KycRepositoryImpl(
    graphqlDatasource: graphqlDatasource,
    storageDatasource: storageDatasource,
  );
});
