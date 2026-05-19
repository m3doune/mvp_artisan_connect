import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;

import '../core/errors/app_exception.dart';
import '../data/datasources/remote/auth_remote_datasource.dart';
import '../domain/entities/user.dart';

/// High-level authentication service.
/// Wraps AuthRemoteDatasource for Google Sign-In + Nhost auth.
class AuthService {
  final nhost_auth.NhostClient _nhost;
  late final AuthRemoteDatasource _datasource;

  AuthService({
    required nhost_auth.NhostClient nhost,
    String? googleServerClientId,
  }) : _nhost = nhost {
    _datasource = AuthRemoteDatasource(
      nhost: nhost,
      serverClientId: googleServerClientId,
    );
  }

  /// Sign in with Google OAuth.
  /// Returns domain User on success.
  /// Throws AuthException on failure.
  Future<User?> signInWithGoogle() async {
    try {
      final nhostUser = await _datasource.signIn();
      return User(
        id: nhostUser.id,
        email: nhostUser.email ?? '',
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Erreur d\'authentification: $e');
    }
  }

  /// Sign out from both Nhost and Google.
  Future<void> signOut() async {
    await _datasource.signOut();
  }

  /// Whether a user is currently authenticated.
  bool get isAuthenticated => _nhost.auth.currentUser != null;

  /// Get the current authenticated user as a domain entity.
  User? get currentUser {
    final nhostUser = _nhost.auth.currentUser;
    if (nhostUser == null) return null;
    return User(
      id: nhostUser.id,
      email: nhostUser.email ?? '',
    );
  }

  /// Expose the underlying datasource for stream access.
  Stream<User?> authStateChanges() {
    return _datasource.authStateChanges().map((nhostUser) {
      if (nhostUser == null) return null;
      return User(
        id: nhostUser.id,
        email: nhostUser.email ?? '',
      );
    });
  }
}
