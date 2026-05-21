import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:artisanconnect/core/constants/app_strings.dart';
import 'package:artisanconnect/core/theme/app_theme.dart';
import 'package:artisanconnect/domain/entities/artisan_search_result.dart';
import 'package:artisanconnect/domain/entities/user.dart';
import 'package:artisanconnect/domain/entities/user_role.dart';
import 'package:artisanconnect/domain/entities/search_filters.dart';
import 'package:artisanconnect/domain/repositories/search_repository.dart';
import 'package:artisanconnect/di/auth_providers.dart';
import 'package:artisanconnect/di/search_providers.dart';
import 'package:artisanconnect/presentation/screens/search/home_screen.dart';
import 'package:artisanconnect/presentation/widgets/search/category_grid.dart';
import 'package:artisanconnect/presentation/widgets/search/zone_selector.dart';

class MockSearchRepository extends Mock implements SearchRepository {}

Widget createTestApp({
  required SearchRepository searchRepository,
  User? user,
}) {
  // Create auth stream based on user
  final authStream = Stream<User?>.value(user);

  return ProviderScope(
    overrides: [
      searchRepositoryProvider.overrideWithValue(searchRepository),
      authStateProvider.overrideWith((ref) => authStream),
    ],
    child: MaterialApp(
      title: AppStrings.appTitle,
      theme: AppTheme.dark,
      home: const HomeScreen(),
    ),
  );
}

class _SearchFiltersFake extends Fake implements SearchFilters {}

void main() {
  late MockSearchRepository mockSearchRepo;

  setUpAll(() {
    registerFallbackValue(_SearchFiltersFake());
  });

  setUp(() {
    mockSearchRepo = MockSearchRepository();
    // Default: return empty list
    when(() => mockSearchRepo.searchArtisans(any()))
        .thenAnswer((_) async => []);
  });

  group('HomeScreen', () {
    testWidgets('renders greeting with user first name', (tester) async {
      final user = User(
        id: '1',
        email: 'test@test.com',
        firstName: 'Amadou',
        role: UserRole.customer,
      );

      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
        user: user,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Bonjour, Amadou'), findsOneWidget);
    });

    testWidgets('renders greeting without name when user has no firstName',
        (tester) async {
      final user = User(
        id: '1',
        email: 'test@test.com',
        role: UserRole.customer,
      );

      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
        user: user,
      ));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.homeGreetingPrefix), findsOneWidget);
    });

    testWidgets('renders search bar with placeholder', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.searchPlaceholder), findsOneWidget);
    });

    testWidgets('renders search icon', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('renders categories section header', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.categoriesTitle), findsOneWidget);
    });

    testWidgets('renders CategoryGrid widget', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryGrid), findsOneWidget);
    });

    testWidgets('renders popular artisans section header', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.popularNearby), findsOneWidget);
    });

    testWidgets('renders ZoneSelector widget', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.byType(ZoneSelector), findsOneWidget);
    });

    testWidgets('shows empty state when no popular artisans',
        (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.emptyNoPopularHeading), findsOneWidget);
      expect(find.text(AppStrings.emptyNoPopularBody), findsOneWidget);
    });

    testWidgets('renders popular artisan cards when available',
        (tester) async {
      final artisans = [
        ArtisanSearchResult(
          id: '1',
          userId: 'u1',
          firstName: 'Moussa',
          lastName: 'Diallo',
          isVerified: true,
          averageRating: 4.8,
          primaryCategory: 'Plombier',
          primaryZone: 'Almadies',
          minDisplacementFee: 2000,
        ),
        ArtisanSearchResult(
          id: '2',
          userId: 'u2',
          firstName: 'Fatou',
          lastName: 'Sy',
          isVerified: true,
          isVerifiedPlus: true,
          averageRating: 4.9,
          primaryCategory: 'Électricien',
          primaryZone: 'Médina',
          minDisplacementFee: 1500,
        ),
        ArtisanSearchResult(
          id: '3',
          userId: 'u3',
          firstName: 'Amadou',
          lastName: 'Fall',
          isVerified: true,
          averageRating: 4.7,
          primaryCategory: 'Maçon',
          primaryZone: 'Yoff',
          minDisplacementFee: 3000,
        ),
      ];

      when(() => mockSearchRepo.searchArtisans(any()))
          .thenAnswer((_) async => artisans);

      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Moussa Diallo'), findsOneWidget);
      expect(find.text('Fatou Sy'), findsOneWidget);
      expect(find.text('Amadou Fall'), findsOneWidget);
    });

    testWidgets('renders notification bell icon', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
    });

    testWidgets('renders see all button when popular artisans available',
        (tester) async {
      final artisans = [
        ArtisanSearchResult(
          id: '1',
          userId: 'u1',
          firstName: 'Moussa',
          lastName: 'Diallo',
          isVerified: true,
          averageRating: 4.8,
          primaryCategory: 'Plombier',
          primaryZone: 'Almadies',
          minDisplacementFee: 2000,
        ),
      ];

      when(() => mockSearchRepo.searchArtisans(any()))
          .thenAnswer((_) async => artisans);

      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.seeAll), findsOneWidget);
    });
  });
}
