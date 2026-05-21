import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

/// Isar database service for local cache.
///
/// NOTE: Isar code generation is currently blocked by SDK compatibility
/// (`isar_generator` conflicts with `build_runner ^2.15.0`). Until that is
/// resolved, the in-memory cache in StaticDataRepositoryImpl uses SeedData.
/// Once isar_generator is compatible, uncomment the Isar.open call.
class IsarService {
  Isar? _isar;
  bool _initialized = false;

  /// Initialize Isar database.
  /// Schema registration deferred until isar_generator is available.
  Future<void> initialize() async {
    if (_initialized) return;
    // TODO: Uncomment when isar_generator is compatible with build_runner:
    // final dir = await getApplicationDocumentsDirectory();
    // _isar = await Isar.open(
    //   [IsarZoneSchema, IsarCategorySchema],
    //   directory: dir.path,
    //   name: 'artisanconnect',
    // );
    _initialized = true;
  }

  /// Get the Isar instance. Throws if not initialized.
  Isar get instance {
    if (_isar == null) {
      throw StateError('Isar not initialized. Call initialize() first.');
    }
    return _isar!;
  }

  /// Close the database connection.
  Future<void> close() async {
    await _isar?.close();
    _isar = null;
    _initialized = false;
  }

  bool get isOpen => _isar != null;
  bool get isInitialized => _initialized;
}
