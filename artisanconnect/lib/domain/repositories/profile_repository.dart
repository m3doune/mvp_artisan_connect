import '../entities/user.dart';
import '../entities/user_role.dart';

/// Abstract profile repository.
/// Implementations handle profile CRUD via Nhost GraphQL.
abstract class ProfileRepository {
  /// Create a new profile after onboarding.
  /// Inserts into the profiles table via GraphQL mutation.
  Future<void> createProfile({
    required String userId,
    required String phone,
    required String firstName,
    required String lastName,
    UserRole role = UserRole.customer,
  });

  /// Fetch a profile by user ID from Nhost.
  /// Returns null if no profile exists for this user.
  Future<User?> getProfile(String userId);

  /// Update the FCM token for a user's profile.
  /// Stores the token in profiles.fcm_token via GraphQL mutation.
  Future<void> updateFcmToken(String userId, String token);
}
