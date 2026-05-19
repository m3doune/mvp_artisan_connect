import '../entities/user_role.dart';
import '../repositories/profile_repository.dart';

/// Use case: Complete onboarding by creating a profile.
/// Delegates to ProfileRepository for the GraphQL mutation.
class CompleteOnboarding {
  final ProfileRepository _repository;

  CompleteOnboarding(this._repository);

  /// Execute profile creation with onboarding data.
  /// Throws ValidationException if input is invalid.
  /// Throws NetworkException on connection failure.
  Future<void> call({
    required String userId,
    required String phone,
    required String firstName,
    required String lastName,
    UserRole role = UserRole.customer,
  }) async {
    return _repository.createProfile(
      userId: userId,
      phone: phone,
      firstName: firstName,
      lastName: lastName,
      role: role,
    );
  }
}
