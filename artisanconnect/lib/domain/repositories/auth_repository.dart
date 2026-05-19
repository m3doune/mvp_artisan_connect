import '../entities/user.dart';

/// Abstract authentication repository.
/// Implementations handle Google Sign-In + Nhost auth exchange.
abstract class AuthRepository {
  /// Sign in with Google OAuth via ID token exchange.
  /// Returns the authenticated User on success.
  /// Throws AuthException on failure (cancelled, no token, Nhost error).
  Future<User?> signInWithGoogle();

  /// Sign out from both Nhost and Google.
  Future<void> signOut();

  /// Stream of auth state changes.
  /// Emits the current User when authenticated, null when signed out.
  Stream<User?> authStateChanges();

  /// Get the currently authenticated user (cached).
  /// Returns null if no active session.
  Future<User?> getCurrentUser();
}
