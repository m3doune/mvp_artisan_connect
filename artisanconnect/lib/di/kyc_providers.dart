import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/graphql/kyc_graphql_datasource.dart';
import '../../data/repositories/kyc_repository_impl.dart';
import '../../domain/repositories/kyc_repository.dart';
import 'providers.dart';

/// KYC GraphQL datasource provider.
final kycGraphqlDatasourceProvider = Provider<KycGraphqlDatasource>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return KycGraphqlDatasource(nhost);
});

/// KYC repository provider — wires datasource to implementation.
final kycRepositoryProvider = Provider<KycRepository>((ref) {
  final datasource = ref.watch(kycGraphqlDatasourceProvider);
  return KycRepositoryImpl(datasource: datasource);
});
