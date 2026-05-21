import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';

import 'package:artisanconnect/core/constants/app_strings.dart';
import 'package:artisanconnect/core/theme/app_theme.dart';
import 'package:artisanconnect/domain/entities/artisan_detail.dart';
import 'package:artisanconnect/domain/entities/review.dart';
import 'package:artisanconnect/domain/repositories/artisan_detail_repository.dart';
import 'package:artisanconnect/di/artisan_detail_providers.dart';
import 'package:artisanconnect/presentation/screens/search/artisan_detail_screen.dart';
import 'package:artisanconnect/presentation/widgets/search/verified_badge.dart';
import 'package:artisanconnect/presentation/widgets/search/review_card.dart';
import 'package:artisanconnect/presentation/widgets/search/sticky_bottom_bar.dart';

class MockArtisanDetailRepository extends Mock
    implements ArtisanDetailRepository {}

Widget createTestApp({
  required ArtisanDetailRepository repository,
}) {
  return ProviderScope(
    overrides: [
      artisanDetailRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      title: AppStrings.appTitle,
      theme: AppTheme.dark,
      home: const ArtisanDetailScreen(artisanId: 'test-artisan-id'),
    ),
  );
}

final testReview = Review(
  id: 'r1',
  customerFirstName: 'Amadou',
  customerLastName: 'Diallo',
  rating: 5,
  tags: ['Propre', 'Rapide'],
  comment: 'Excellent travail !',
  artisanResponse: 'Merci beaucoup !',
  artisanResponseAt: DateTime(2026, 5, 21),
  createdAt: DateTime(2026, 5, 20),
);

final testArtisanDetail = ArtisanDetail(
  id: 'a1',
  userId: 'u1',
  firstName: 'Moussa',
  lastName: 'Fall',
  avatarUrl: null,
  bio: 'Plombier avec 10 ans d\'expérience.',
  yearsExperience: 10,
  minDisplacementFee: 5000,
  isVerified: true,
  isVerifiedPlus: false,
  averageRating: 4.8,
  totalReviews: 42,
  totalCompletedJobs: 150,
  categories: ['Plomberie', 'Chauffage'],
  zones: ['Almadies', 'Médina'],
  recentReviews: [testReview],
);

void main() {
  late MockArtisanDetailRepository mockRepo;

  setUp(() {
    mockRepo = MockArtisanDetailRepository();
    when(() => mockRepo.getArtisanDetail(any()))
        .thenAnswer((_) async => testArtisanDetail);
  });

  group('ArtisanDetailScreen', () {
    testWidgets('shows loading state initially', (tester) async {
      // Delay slightly to trigger loading state
      when(() => mockRepo.getArtisanDetail(any()))
          .thenAnswer((_) async {
        await Future.delayed(const Duration(seconds: 1));
        return testArtisanDetail;
      });

      await tester.pumpWidget(createTestApp(repository: mockRepo));

      // Loading indicator should be visible
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for the delayed future to complete
      await tester.pumpAndSettle();
    });

    testWidgets('renders artisan name and photo', (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.text('Moussa Fall'), findsOneWidget);
    });

    testWidgets('renders VerifiedBadge for verified artisan', (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.byType(VerifiedBadge), findsOneWidget);
    });

    testWidgets('renders rating display', (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.textContaining('4.8'), findsWidgets);
    });

    testWidgets('renders stats row with experience, bookings, acceptance',
        (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      // Check for the specific formatted stat text
      expect(find.text('10 ans d\'expérience'), findsOneWidget);
      expect(find.text('150 bookings'), findsOneWidget);
      expect(find.text('100% accepté'), findsOneWidget);
    });

    testWidgets('renders À propos section with bio', (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.aboutSection), findsOneWidget);
      expect(
        find.text("Plombier avec 10 ans d'expérience."),
        findsOneWidget,
      );
    });

    testWidgets('renders Services section with category names',
        (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.servicesSection), findsOneWidget);
      expect(find.text('Plomberie'), findsOneWidget);
      expect(find.text('Chauffage'), findsOneWidget);
    });

    testWidgets('renders Zone de service section', (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.serviceZoneSection), findsOneWidget);
      expect(find.textContaining('Almadies'), findsWidgets);
      expect(find.textContaining('Médina'), findsWidgets);
    });

    testWidgets('renders Avis récents section with ReviewCard',
        (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.recentReviewsSection), findsOneWidget);
      expect(find.byType(ReviewCard), findsOneWidget);
    });

    testWidgets('renders StickyBottomBar with Réserver button',
        (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.byType(StickyBottomBar), findsOneWidget);
      expect(find.text('Réserver'), findsOneWidget);
    });

    testWidgets('"Contacter" is absent (D-11)', (tester) async {
      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.textContaining('Contacter'), findsNothing);
    });

    testWidgets('shows error state when repository returns null',
        (tester) async {
      when(() => mockRepo.getArtisanDetail(any()))
          .thenAnswer((_) async => null);

      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.text('Erreur'), findsOneWidget);
    });

    testWidgets('shows "Aucun avis" when no reviews', (tester) async {
      final detailNoReviews = ArtisanDetail(
        id: 'a2',
        userId: 'u2',
        firstName: 'Fatou',
        lastName: 'Sy',
        bio: 'Électricienne.',
        yearsExperience: 5,
        minDisplacementFee: 3000,
        isVerified: true,
        isVerifiedPlus: true,
        averageRating: 4.9,
        totalReviews: 0,
        totalCompletedJobs: 80,
        categories: ['Électricité'],
        zones: ['Yoff'],
        recentReviews: [],
      );

      when(() => mockRepo.getArtisanDetail(any()))
          .thenAnswer((_) async => detailNoReviews);

      await tester.pumpWidget(createTestApp(repository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.text('Aucun avis pour le moment'), findsOneWidget);
    });
  });
}
