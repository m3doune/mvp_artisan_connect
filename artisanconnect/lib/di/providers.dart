import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/isar_service.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/profile_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/profile_repository.dart';
import '../domain/usecases/sign_in_with_google.dart';
import '../domain/usecases/complete_onboarding.dart';
import '../domain/usecases/store_fcm_token.dart';

// Re-export specialized providers.
export 'auth_providers.dart';
export 'nav_providers.dart';
export 'search_providers.dart';

/// NhostClient provider — created once in main() and passed via overrideWithValue.
/// Never create NhostClient inside a provider's build().
final nhostClientProvider = Provider<nhost_auth.NhostClient>((ref) {
  throw UnimplementedError(
    'nhostClientProvider must be overridden with overrideWithValue in main().',
  );
});

/// Google Server Client ID for OAuth.
/// Pass via --dart-define=GOOGLE_WEB_CLIENT_ID.
final googleClientIdProvider = Provider<String>((ref) {
  return const String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
});

/// Auth service instance.
final authServiceProvider = Provider<AuthService>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  final googleClientId = ref.watch(googleClientIdProvider);
  return AuthService(nhost: nhost, googleServerClientId: googleClientId);
});

/// Notification service instance.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return NotificationService(nhost: nhost);
});

/// Isar service instance.
final isarServiceProvider = Provider<IsarService>((ref) {
  return IsarService();
});

/// Auth repository implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  final googleClientId = ref.watch(googleClientIdProvider);
  return AuthRepositoryImpl(nhost: nhost, googleServerClientId: googleClientId);
});

/// Profile repository implementation.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return ProfileRepositoryImpl(nhost: nhost);
});

/// Use cases.
final signInWithGoogleProvider = Provider<SignInWithGoogle>((ref) {
  return SignInWithGoogle(ref.watch(authRepositoryProvider));
});

final completeOnboardingProvider = Provider<CompleteOnboarding>((ref) {
  return CompleteOnboarding(ref.watch(profileRepositoryProvider));
});

final storeFcmTokenProvider = Provider<StoreFcmToken>((ref) {
  return StoreFcmToken(ref.watch(profileRepositoryProvider));
});
