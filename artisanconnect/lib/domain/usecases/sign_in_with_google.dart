import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case: Sign in with Google OAuth.
/// Delegates to AuthRepository for the ID token exchange.
class SignInWithGoogle {
  final AuthRepository _repository;

  SignInWithGoogle(this._repository);

  /// Execute the Google sign-in flow.
  /// Returns User on success, null if cancelled.
  /// Throws AuthException on failure.
  Future<User?> call() async {
    return _repository.signInWithGoogle();
  }
}
