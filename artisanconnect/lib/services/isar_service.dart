import 'package:isar/isar.dart';

// Required for Isar code generation — run `dart run build_runner build`
// after modifying @collection classes.
// part 'isar_service.g.dart';

/// Cached category for offline search (Phase 3+).
@collection
class CachedCategory {
  Id id = Isar.autoIncrement;
  late String name;
  late String slug;
  late String icon;
}

/// Cached zone for offline location selection (Phase 3+).
@collection
class CachedZone {
  Id id = Isar.autoIncrement;
  late String name;
  late String type; // 'commune' or 'quartier'
}

/// Isar database service for local cache.
/// Initializes asynchronously after runApp (non-blocking).
class IsarService {
  Isar? _isar;
  bool _initialized = false;

  /// Initialize Isar with category and zone schemas.
  /// Called in background after runApp — does not block startup.
  ///
  /// Stub for Phase 1: actual Isar operations deferred to Phase 3.
  /// To enable: run `dart run build_runner build` and uncomment the
  /// `Isar.open` call below.
  Future<void> initialize() async {
    if (_initialized) return;
    // TODO(Phase 3): Uncomment after running `dart run build_runner build`:
    // final dir = await getApplicationDocumentsDirectory();
    // _isar = await Isar.open(
    //   [CachedCategorySchema, CachedZoneSchema],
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
