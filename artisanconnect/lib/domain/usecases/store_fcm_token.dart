import '../repositories/profile_repository.dart';

/// Use case: Store FCM token in the user's profile.
/// Delegates to ProfileRepository for the GraphQL mutation.
class StoreFcmToken {
  final ProfileRepository _repository;

  StoreFcmToken(this._repository);

  /// Store the FCM token for the given user.
  /// No-op if userId is empty or token is null.
  Future<void> call(String userId, String token) async {
    if (userId.isEmpty || token.isEmpty) return;
    return _repository.updateFcmToken(userId, token);
  }
}
