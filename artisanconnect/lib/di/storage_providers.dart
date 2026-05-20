import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/storage/nhost_storage_datasource.dart';
import 'providers.dart';

/// Nhost Storage datasource provider.
final nhostStorageProvider = Provider<NhostStorageDatasource>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return NhostStorageDatasource(nhost);
});
