import 'package:flutter_test/flutter_test.dart';
import 'package:artisanconnect/domain/entities/user.dart';
import 'package:artisanconnect/domain/entities/user_role.dart';

void main() {
  group('UserRole', () {
    test('customer is the default', () {
      expect(UserRole.customer, equals(UserRole.customer));
      expect(UserRole.fromJson(null), equals(UserRole.customer));
      expect(UserRole.fromJson('customer'), equals(UserRole.customer));
    });

    test('fromJson parses artisan', () {
      expect(UserRole.fromJson('artisan'), equals(UserRole.artisan));
    });

    test('fromJson defaults to customer on unknown values', () {
      expect(UserRole.fromJson('unknown'), equals(UserRole.customer));
    });

    test('toJson returns lowercase name', () {
      expect(UserRole.customer.toJson(), equals('customer'));
      expect(UserRole.artisan.toJson(), equals('artisan'));
    });
  });

  group('User.hasCompletedOnboarding', () {
    test('returns false when phone is null', () {
      const user = User(
        id: '1',
        email: 'test@example.com',
        phone: null,
        firstName: 'John',
        lastName: 'Doe',
      );
      expect(user.hasCompletedOnboarding, isFalse);
    });

    test('returns true when all fields populated', () {
      const user = User(
        id: '1',
        email: 'test@example.com',
        phone: '+221771234567',
        firstName: 'John',
        lastName: 'Doe',
      );
      expect(user.hasCompletedOnboarding, isTrue);
    });

    test('returns false when firstName is null', () {
      const user = User(
        id: '1',
        email: 'test@example.com',
        phone: '+221771234567',
        firstName: null,
        lastName: 'Doe',
      );
      expect(user.hasCompletedOnboarding, isFalse);
    });

    test('returns false when lastName is null', () {
      const user = User(
        id: '1',
        email: 'test@example.com',
        phone: '+221771234567',
        firstName: 'John',
        lastName: null,
      );
      expect(user.hasCompletedOnboarding, isFalse);
    });
  });

  group('User.fromJson', () {
    test('parses snake_case GraphQL response', () {
      final user = User.fromJson({
        'user_id': 'uuid-1',
        'email': 'test@example.com',
        'phone': '+221771234567',
        'first_name': 'John',
        'last_name': 'Doe',
        'role': 'artisan',
      });

      expect(user.id, 'uuid-1');
      expect(user.email, 'test@example.com');
      expect(user.phone, '+221771234567');
      expect(user.firstName, 'John');
      expect(user.lastName, 'Doe');
      expect(user.role, UserRole.artisan);
      expect(user.hasCompletedOnboarding, isTrue);
    });
  });
}
