import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;
import 'package:nhost_auth_dart/nhost_auth_dart.dart' as nhost_auth_dart;

import 'package:artisanconnect/services/notification_service.dart';

// Mocks
class MockNhostClient extends Mock implements nhost_auth.NhostClient {}
class MockNhostAuthClient extends Mock implements nhost_auth_dart.NhostAuthClient {}

void main() {
  late MockNhostClient mockNhost;
  late MockNhostAuthClient mockAuthClient;
  late NotificationService notificationService;

  setUp(() {
    mockNhost = MockNhostClient();
    mockAuthClient = MockNhostAuthClient();
    when(() => mockNhost.auth).thenReturn(mockAuthClient);
    when(() => mockAuthClient.currentUser).thenReturn(null);

    notificationService = NotificationService(nhost: mockNhost);
  });

  group('initialize', () {
    test('does nothing when currentUser is null', () async {
      when(() => mockAuthClient.currentUser).thenReturn(null);

      // Should not throw even without Firebase initialized
      await notificationService.initialize();

      expect(notificationService.isInitialized, isTrue);
    });
  });

  group('isInitialized', () {
    test('is false before initialize', () {
      expect(notificationService.isInitialized, isFalse);
    });

    test('is true after initialize', () async {
      when(() => mockAuthClient.currentUser).thenReturn(null);
      await notificationService.initialize();
      expect(notificationService.isInitialized, isTrue);
    });
  });
}
