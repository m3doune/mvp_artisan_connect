import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;

import '../data/datasources/remote/graphql_client.dart';

/// FCM token capture and storage service.
/// Per D-01 through D-04: token goes to Nhost profiles table only,
/// captured after successful Google auth, updated on each login.
class NotificationService {
  final nhost_auth.NhostClient _nhost;
  late final GraphqlClient _graphql;
  bool _initialized = false;

  NotificationService({
    required nhost_auth.NhostClient nhost,
  }) : _nhost = nhost {
    _graphql = GraphqlClient(nhost: nhost);
  }

  /// Initialize FCM: request permission, get token, store in profiles.
  /// Call AFTER successful sign-in (per D-03), not in main.dart.
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Request permission (required for Android 13+ and iOS)
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        // Get FCM token
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await _storeFcmToken(token);
        }

        // Listen for token refresh
        FirebaseMessaging.instance.onTokenRefresh.listen(_storeFcmToken);
      } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
        // Android 13+: permission denied but token may still be available
        // for background messages. Log warning but continue.
        // ignore: avoid_print
        print('Notification permission denied — FCM token may not be stored');
      }
    } catch (e) {
      // Non-fatal: auth flow should continue even if FCM fails
      // ignore: avoid_print
      print('FCM initialization failed: $e');
    }

    _initialized = true;
  }

  /// Store FCM token in the user's profile via GraphQL mutation.
  Future<void> _storeFcmToken(String token) async {
    final userId = _nhost.auth.currentUser?.id;
    if (userId == null) return;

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

  bool get isInitialized => _initialized;
}
