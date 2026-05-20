import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;

import '../data/datasources/remote/graphql_client.dart';

/// Global navigator key for notification-triggered navigation.
/// Set in main.dart so NotificationService can navigate without context.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// FCM token capture, storage, and notification handling service.
///
/// Per D-01 through D-04: token goes to Nhost profiles table only,
/// captured after successful Google auth, updated on each login.
/// Handles foreground messages and notification taps for KYC results (NOTF-04).
class NotificationService {
  final nhost_auth.NhostClient _nhost;
  late final GraphqlClient _graphql;
  bool _initialized = false;

  NotificationService({
    required nhost_auth.NhostClient nhost,
  }) : _nhost = nhost {
    _graphql = GraphqlClient(nhost: nhost);
  }

  /// Initialize FCM: request permission, get token, store in profiles,
  /// set up foreground message and notification tap handlers.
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

      // Handle foreground messages.
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification tap (app was in background).
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Handle initial message (app was terminated).
      final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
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

  /// Handle foreground FCM messages.
  /// For KYC result notifications, shows a snackbar and offers navigation.
  void _handleForegroundMessage(RemoteMessage message) {
    final data = message.data;
    final type = data['type'] as String?;

    if (type == 'kyc_review') {
      final context = navigatorKey.currentContext;
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.notification?.body ?? 'Votre statut KYC a été mis à jour',
            ),
            action: SnackBarAction(
              label: 'Voir',
              textColor: Colors.white,
              onPressed: () {
                _navigateToKycStatus(data);
              },
            ),
          ),
        );
      }
    }
  }

  /// Handle notification tap — navigate to relevant screen.
  void _handleNotificationTap(RemoteMessage message) {
    final data = message.data;
    final type = data['type'] as String?;

    switch (type) {
      case 'kyc_review':
        _navigateToKycStatus(data);
        break;
      // Other notification types will be added in future phases.
    }
  }

  /// Navigate to KYC status screen based on notification data.
  void _navigateToKycStatus(Map<String, dynamic> data) {
    final artisanId = data['artisan_id'] as String?;
    if (artisanId == null) return;

    final context = navigatorKey.currentContext;
    if (context == null) return;

    // Navigate to KYC status screen.
    // Uses pushAndRemoveUntil to clear the navigation stack.
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/kyc-status',
      (route) => false,
      arguments: artisanId,
    );
  }

  bool get isInitialized => _initialized;
}
