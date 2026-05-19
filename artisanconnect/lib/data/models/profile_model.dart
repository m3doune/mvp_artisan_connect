import '../../domain/entities/user.dart';
import '../../domain/entities/user_role.dart';

/// Data model for the profiles table.
/// Maps snake_case GraphQL response keys to camelCase Dart fields.
class ProfileModel extends User {
  final String profileId;
  final String preferredLanguage;
  final bool notificationEnabled;
  final String? fcmToken;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProfileModel({
    required super.id,
    required super.email,
    super.phone,
    super.firstName,
    super.lastName,
    super.role = UserRole.customer,
    super.avatarUrl,
    required this.profileId,
    this.preferredLanguage = 'fr',
    this.notificationEnabled = true,
    this.fcmToken,
    this.createdAt,
    this.updatedAt,
  });

  /// Parse from GraphQL response (snake_case keys from Hasura).
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['user_id'] as String? ?? json['id'] as String? ?? '',
      email: json['email'] as String? ??
          json['user']?['email'] as String? ??
          '',
      phone: json['phone'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      role: UserRole.fromJson(json['role'] as String?),
      avatarUrl: json['avatar_url'] as String?,
      profileId: json['id'] as String? ?? '',
      preferredLanguage: json['preferred_language'] as String? ?? 'fr',
      notificationEnabled: json['notification_enabled'] as bool? ?? true,
      fcmToken: json['fcm_token'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Serialize to JSON for GraphQL mutations.
  @override
  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'phone': phone,
      'first_name': firstName,
      'last_name': lastName,
      'role': role.toJson(),
      'preferred_language': preferredLanguage,
      'notification_enabled': notificationEnabled,
      'fcm_token': fcmToken,
    };
  }

  /// Convert to domain User entity.
  User toDomain() {
    return User(
      id: id,
      email: email,
      phone: phone,
      firstName: firstName,
      lastName: lastName,
      role: role,
      avatarUrl: avatarUrl,
    );
  }
}
