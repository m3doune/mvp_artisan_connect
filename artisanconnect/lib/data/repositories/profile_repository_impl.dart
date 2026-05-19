import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;

import '../../domain/entities/user.dart' as domain;
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/remote/graphql_client.dart';
import '../models/profile_model.dart';

/// Implementation of ProfileRepository.
/// Uses Nhost GraphQL for profile CRUD operations.
class ProfileRepositoryImpl implements ProfileRepository {
  final GraphqlClient _graphql;

  ProfileRepositoryImpl({required nhost_auth.NhostClient nhost})
      : _graphql = GraphqlClient(nhost: nhost);

  @override
  Future<void> createProfile({
    required String userId,
    required String phone,
    required String firstName,
    required String lastName,
    UserRole role = UserRole.customer,
  }) async {
    const mutation = r'''
      mutation CreateProfile(
        $user_id: uuid!,
        $phone: String!,
        $first_name: String!,
        $last_name: String!,
        $role: String!
      ) {
        insert_profiles_one(
          object: {
            user_id: $user_id,
            phone: $phone,
            first_name: $first_name,
            last_name: $last_name,
            role: $role
          }
        ) {
          id
        }
      }
    ''';

    await _graphql.request(
      mutation,
      variables: {
        'user_id': userId,
        'phone': phone,
        'first_name': firstName,
        'last_name': lastName,
        'role': role.toJson(),
      },
    );
  }

  @override
  Future<domain.User?> getProfile(String userId) async {
    const query = r'''
      query GetProfile($userId: uuid!) {
        profiles(where: { user_id: { _eq: $userId } }, limit: 1) {
          id
          user_id
          email
          phone
          first_name
          last_name
          avatar_url
          role
          preferred_language
          notification_enabled
          fcm_token
          created_at
          updated_at
        }
      }
    ''';

    final data = await _graphql.request(
      query,
      variables: {'userId': userId},
    );

    final profiles = data['profiles'] as List<dynamic>?;
    if (profiles == null || profiles.isEmpty) return null;

    return ProfileModel.fromJson(profiles.first as Map<String, dynamic>)
        .toDomain();
  }

  @override
  Future<void> updateFcmToken(String userId, String token) async {
    const mutation = r'''
      mutation UpdateFcmToken($userId: uuid!, $token: String!) {
        update_profiles(
          where: { user_id: { _eq: $userId } }
          _data: { fcm_token: $token }
        ) {
          affected_rows
        }
      }
    ''';

    await _graphql.request(
      mutation,
      variables: {
        'userId': userId,
        'token': token,
      },
    );
  }
}
