import 'user_role.dart';

/// Domain user entity — maps to Nhost auth user + profiles table.
///
/// `hasCompletedOnboarding` is computed: returns true only when phone,
/// firstName, and lastName are all non-null. This is how we detect new
/// vs returning users (no onboarding_completed column in schema).
class User {
  final String id;
  final String email;
  final String? phone;
  final String? firstName;
  final String? lastName;
  final UserRole role;
  final String? avatarUrl;

  const User({
    required this.id,
    required this.email,
    this.phone,
    this.firstName,
    this.lastName,
    this.role = UserRole.customer,
    this.avatarUrl,
  });

  /// Returns true when all onboarding fields are populated.
  bool get hasCompletedOnboarding =>
      phone != null && firstName != null && lastName != null;

  /// Create a User from a JSON map (GraphQL response from Nhost profiles).
  /// Expects snake_case keys as returned by Hasura.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['user_id'] as String? ?? json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      role: UserRole.fromJson(json['role'] as String?),
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  /// Serialize to JSON map for mutations.
  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'email': email,
      'phone': phone,
      'first_name': firstName,
      'last_name': lastName,
      'role': role.toJson(),
      'avatar_url': avatarUrl,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? phone,
    String? firstName,
    String? lastName,
    UserRole? role,
    String? avatarUrl,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, role: $role, '
        'hasCompletedOnboarding: $hasCompletedOnboarding)';
  }
}
