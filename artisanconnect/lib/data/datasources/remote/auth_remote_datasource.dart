import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;
import 'package:nhost_sdk/nhost_sdk.dart' as nhost;

import '../../../core/errors/app_exception.dart';

/// Handles Google Sign-In + Nhost auth exchange.
/// Pattern: google_sign_in → extract ID token → nhost.auth.signInIdToken().
class AuthRemoteDatasource {
  final nhost_auth.NhostClient _nhost;
  late final GoogleSignIn _googleSignIn;

  AuthRemoteDatasource({
    required nhost_auth.NhostClient nhost,
    String? serverClientId,
  }) : _nhost = nhost {
    _googleSignIn = GoogleSignIn.instance;
    if (serverClientId != null && serverClientId.isNotEmpty) {
      _googleSignIn.initialize(serverClientId: serverClientId);
    }
  }

  /// Sign in with Google and exchange ID token with Nhost Auth.
  /// Returns the Nhost session user on success.
  /// Throws AuthException on cancellation, missing token, or Nhost error.
  Future<nhost.User> signIn() async {
    try {
      // Trigger native Google sign-in
      final googleUser = await _googleSignIn.authenticate();

      // Extract ID token
      final auth = googleUser.authentication;
      final idToken = auth.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthException('Token Google manquant');
      }

      // Exchange with Nhost Auth
      final response = await _nhost.auth.signInIdToken(
        provider: 'google',
        idToken: idToken,
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException('Erreur d\'authentification');
      }

      return user;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Erreur d\'authentification: $e');
    }
  }

  /// Sign out from both Nhost and Google.
  Future<void> signOut() async {
    await _nhost.auth.signOut();
    await _googleSignIn.signOut();
  }

  /// Stream of Nhost auth state changes.
  /// Uses the NhostAuthClient callback mechanism.
  Stream<nhost.User?> authStateChanges() {
    final controller = StreamController<nhost.User?>();

    // Emit current state
    controller.add(_nhost.auth.currentUser);

    // Listen for changes
    final unsubscribe = _nhost.auth.addAuthStateChangedCallback((_) {
      controller.add(_nhost.auth.currentUser);
    });

    // Clean up on cancel
    controller.onCancel = () {
      unsubscribe();
      controller.close();
    };

    return controller.stream;
  }

  /// Get the current Nhost authenticated user.
  nhost.User? getCurrentUser() {
    return _nhost.auth.currentUser;
  }
}
