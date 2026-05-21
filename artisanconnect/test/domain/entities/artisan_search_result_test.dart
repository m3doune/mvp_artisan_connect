import 'package:flutter_test/flutter_test.dart';
import 'package:artisanconnect/domain/entities/artisan_search_result.dart';

void main() {
  group('ArtisanSearchResult', () {
    test('creates with all fields', () {
      final result = ArtisanSearchResult(
        id: 'uuid-1',
        userId: 'user-1',
        firstName: 'Mamadou',
        lastName: 'Diallo',
        avatarUrl: 'https://example.com/avatar.jpg',
        bio: 'Plombier expérimenté',
        yearsExperience: 8,
        minDisplacementFee: 5000,
        isVerified: true,
        isVerifiedPlus: false,
        averageRating: 4.5,
        totalReviews: 12,
        primaryCategory: 'Plomberie',
        primaryZone: 'Plateau',
      );

      expect(result.id, 'uuid-1');
      expect(result.firstName, 'Mamadou');
      expect(result.lastName, 'Diallo');
      expect(result.averageRating, 4.5);
      expect(result.totalReviews, 12);
      expect(result.primaryCategory, 'Plomberie');
      expect(result.primaryZone, 'Plateau');
    });

    group('relevanceScore', () {
      test('computes correctly for verified artisan with rating',
          () {
        final result = ArtisanSearchResult(
          id: '1',
          userId: 'u1',
          firstName: 'Test',
          lastName: 'User',
          averageRating: 4.0,
          isVerified: true,
          isVerifiedPlus: false,
        );

        // (4.0 * 0.5) + (true * 0.3) + (false * 0.2) = 2.0 + 0.3 + 0.0 = 2.3
        expect(result.relevanceScore, closeTo(2.3, 0.001));
      });

      test('computes correctly for verified plus artisan', () {
        final result = ArtisanSearchResult(
          id: '1',
          userId: 'u1',
          firstName: 'Test',
          lastName: 'User',
          averageRating: 5.0,
          isVerified: true,
          isVerifiedPlus: true,
        );

        // (5.0 * 0.5) + (true * 0.3) + (true * 0.2) = 2.5 + 0.3 + 0.2 = 3.0
        expect(result.relevanceScore, closeTo(3.0, 0.001));
      });

      test('computes correctly for unverified artisan', () {
        final result = ArtisanSearchResult(
          id: '1',
          userId: 'u1',
          firstName: 'Test',
          lastName: 'User',
          averageRating: 3.5,
          isVerified: false,
          isVerifiedPlus: false,
        );

        // (3.5 * 0.5) + (false * 0.3) + (false * 0.2) = 1.75 + 0.0 + 0.0 = 1.75
        expect(result.relevanceScore, closeTo(1.75, 0.001));
      });

      test('matches the Postgres artisan_search_score function exactly',
          () {
        // Test the D-13 formula against known values
        // Postgres: (average_rating * 0.5) + (is_verified ? 0.3 : 0) + (is_verified_plus ? 0.2 : 0)
        final testCases = [
          (rating: 4.8, verified: true, verifiedPlus: false, expected: 2.7),
          (rating: 4.2, verified: true, verifiedPlus: true, expected: 2.6),
          (rating: 0.0, verified: false, verifiedPlus: false, expected: 0.0),
          (rating: 5.0, verified: true, verifiedPlus: true, expected: 3.0),
          (rating: 3.0, verified: false, verifiedPlus: false, expected: 1.5),
        ];

        for (final tc in testCases) {
          final result = ArtisanSearchResult(
            id: '1',
            userId: 'u1',
            firstName: 'Test',
            lastName: 'User',
            averageRating: tc.rating,
            isVerified: tc.verified,
            isVerifiedPlus: tc.verifiedPlus,
          );

          expect(
            result.relevanceScore,
            closeTo(tc.expected, 0.001),
            reason:
                'rating=${tc.rating}, verified=${tc.verified}, verifiedPlus=${tc.verifiedPlus}',
          );
        }
      });
    });
  });
}
