import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;
import 'package:nhost_auth_dart/nhost_auth_dart.dart' as nhost_auth_dart;
import 'package:nhost_sdk/nhost_sdk.dart' as nhost_sdk;

import 'package:artisanconnect/core/errors/app_exception.dart';
import 'package:artisanconnect/services/auth_service.dart';

// Mocks
class MockNhostClient extends Mock implements nhost_auth.NhostClient {}
class MockNhostAuthClient extends Mock implements nhost_auth_dart.NhostAuthClient {}
class MockNhostUser extends Mock implements nhost_sdk.User {}
class MockAuthResponse extends Mock implements nhost_sdk.AuthResponse {}

void main() {
  late MockNhostClient mockNhost;
  late MockNhostAuthClient mockAuthClient;
  late AuthService authService;

  setUp(() {
    mockNhost = MockNhostClient();
    mockAuthClient = MockNhostAuthClient();
    when(() => mockNhost.auth).thenReturn(mockAuthClient);
    when(() => mockAuthClient.currentUser).thenReturn(null);

    authService = AuthService(nhost: mockNhost);
  });

  group('signInWithGoogle', () {
    test('throws AuthException when sign-in fails', () async {
      // The service wraps errors in AuthException
      expect(
        () => authService.signInWithGoogle(),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('signOut', () {
    test('calls signOut on auth client', () async {
      final mockResponse = MockAuthResponse();
      when(() => mockAuthClient.signOut()).thenAnswer((_) async => mockResponse);

      // Note: GoogleSignIn.instance.signOut() is also called but cannot be
      // mocked (singleton). We verify the Nhost side here.
      try {
        await authService.signOut();
      } catch (_) {
        // Expected: GoogleSignIn singleton throws in test environment
      }

      verify(() => mockAuthClient.signOut()).called(1);
    });
  });

  group('isAuthenticated', () {
    test('returns false when no user', () {
      when(() => mockAuthClient.currentUser).thenReturn(null);
      expect(authService.isAuthenticated, isFalse);
    });

    test('returns true when user exists', () {
      final mockUser = MockNhostUser();
      when(() => mockAuthClient.currentUser).thenReturn(mockUser);
      expect(authService.isAuthenticated, isTrue);
    });
  });

  group('currentUser', () {
    test('returns null when not authenticated', () {
      when(() => mockAuthClient.currentUser).thenReturn(null);
      expect(authService.currentUser, isNull);
    });

    test('returns domain User when authenticated', () {
      final mockUser = MockNhostUser();
      when(() => mockUser.id).thenReturn('test-id');
      when(() => mockUser.email).thenReturn('test@example.com');
      when(() => mockAuthClient.currentUser).thenReturn(mockUser);

      final user = authService.currentUser;

      expect(user, isNotNull);
      expect(user!.id, 'test-id');
      expect(user.email, 'test@example.com');
    });
  });
}
