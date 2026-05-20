import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/notification_service.dart';
import 'providers.dart';

/// Firebase Messaging provider.
final firebaseMessagingProvider = Provider<FirebaseMessaging>((ref) {
  return FirebaseMessaging.instance;
});

/// Notification service provider — wires FirebaseMessaging and NhostClient.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  final nhost = ref.watch(nhostClientProvider);
  return NotificationService(nhost: nhost);
});
