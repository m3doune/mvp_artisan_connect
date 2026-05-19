import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/user.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import 'providers.dart';

/// Auth state as a stream — watches Nhost auth state changes.
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges();
});

/// Auth notifier — handles sign-in/sign-out actions.
final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, User?>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<User?> {
  late final AuthService _authService;
  late final NotificationService _notificationService;

  @override
  Future<User?> build() async {
    _authService = ref.read(authServiceProvider);
    _notificationService = ref.read(notificationServiceProvider);

    // Return current user if already authenticated
    return _authService.currentUser;
  }

  /// Sign in with Google, then capture FCM token.
  Future<User?> signInWithGoogle() async {
    state = const AsyncValue.loading();

    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        // Capture FCM token after successful auth (per D-03)
        try {
          await _notificationService.initialize();
        } catch (e) {
          // Non-fatal: continue even if FCM fails
        }
        state = AsyncValue.data(user);
      } else {
        state = const AsyncValue.data(null);
      }
      return user;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// Sign out and clear state.
  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await _authService.signOut();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

/// Profile state — fetches profile from Nhost to determine onboarding status.
final profileStateProvider = FutureProvider<User?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.value;
  if (user == null) return null;

  final profileRepo = ref.watch(profileRepositoryProvider);
  return profileRepo.getProfile(user.id);
});
