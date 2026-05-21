import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:artisanconnect/core/constants/app_strings.dart';
import 'package:artisanconnect/core/theme/app_theme.dart';
import 'package:artisanconnect/domain/entities/artisan_search_result.dart';
import 'package:artisanconnect/domain/entities/search_filters.dart';
import 'package:artisanconnect/domain/repositories/search_repository.dart';
import 'package:artisanconnect/di/search_providers.dart';
import 'package:artisanconnect/presentation/screens/search/search_results_screen.dart';
import 'package:artisanconnect/presentation/widgets/search/artisan_card.dart';
import 'package:artisanconnect/presentation/screens/search/search_results_notifier.dart';

class MockSearchRepository extends Mock implements SearchRepository {}

class _SearchFiltersFake extends Fake implements SearchFilters {}

Widget createTestApp({
  required SearchRepository searchRepository,
  String? query,
  String? categorySlug,
  String? zoneName,
}) {
  final router = GoRouter(
    initialLocation: '/search',
    routes: [
      GoRoute(
        path: '/search',
        builder: (_, __) => SearchResultsScreen(
          query: query,
          categorySlug: categorySlug,
          zoneName: zoneName,
        ),
      ),
      GoRoute(
        path: '/artisan/:id',
        builder: (_, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Artisan ${state.pathParameters['id']}'),
            ),
          );
        },
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      searchRepositoryProvider.overrideWithValue(searchRepository),
    ],
    child: MaterialApp.router(
      title: AppStrings.appTitle,
      theme: AppTheme.dark,
      routerConfig: router,
    ),
  );
}

void main() {
  late MockSearchRepository mockSearchRepo;

  setUpAll(() {
    registerFallbackValue(_SearchFiltersFake());
  });

  setUp(() {
    SearchResultsNotifier.clearCache();
    mockSearchRepo = MockSearchRepository();
    // Default: return empty list
    when(() => mockSearchRepo.searchArtisans(any()))
        .thenAnswer((_) async => []);
  });

  group('SearchResultsScreen', () {
    testWidgets('renders back button', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('renders search bar', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('renders filter chips', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.textContaining('Note'), findsWidgets);
      expect(find.textContaining('Prix'), findsWidgets);
      expect(find.textContaining('Vérifié'), findsWidgets);
      expect(find.textContaining('Disponible'), findsWidgets);
    });

    testWidgets('renders default title when no params', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.results), findsOneWidget);
    });

    testWidgets('shows empty state when no results', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.emptyNoArtisansHeading), findsOneWidget);
      expect(find.text(AppStrings.emptyNoArtisansBody), findsOneWidget);
    });

    testWidgets('renders artisan cards when results available',
        (tester) async {
      when(() => mockSearchRepo.searchArtisans(any()))
          .thenAnswer((_) async => [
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
              ]);

      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Moussa Diallo'), findsOneWidget);
      expect(find.byType(ArtisanCard), findsOneWidget);
    });

    testWidgets('shows Charger plus button when hasMore',
        (tester) async {
      // Use enough results for hasMore=true but not too many for the viewport
      // With default limit=20, we need exactly 20 results for hasMore=true
      // The "Charger plus" is the last item in the list (index 20)
      final results = List.generate(20, (i) {
        return ArtisanSearchResult(
          id: '${i + 1}',
          userId: 'u${i + 1}',
          firstName: 'Artisan${i + 1}',
          isVerified: true,
          averageRating: 4.0,
          primaryCategory: 'Plombier',
          primaryZone: 'Almadies',
        );
      });

      reset(mockSearchRepo);
      when(() => mockSearchRepo.searchArtisans(any()))
          .thenAnswer((_) async => results);

      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      // Scroll down to find "Charger plus" at the bottom of the list
      await tester.scrollUntilVisible(
        find.text(AppStrings.loadMore),
        200.0,
        scrollable: find.byType(Scrollable).last,
      );

      expect(find.text(AppStrings.loadMore), findsOneWidget);
    });

    testWidgets('hides Charger plus when no results',
        (tester) async {
      when(() => mockSearchRepo.searchArtisans(any()))
          .thenAnswer((_) async => []);

      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.loadMore), findsNothing);
    });

    testWidgets('renders decorative map icon', (tester) async {
      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.map_outlined), findsOneWidget);
    });

    testWidgets('shows error state on search failure', (tester) async {
      when(() => mockSearchRepo.searchArtisans(any()))
          .thenAnswer((_) async => throw Exception('Network error'));

      await tester.pumpWidget(createTestApp(
        searchRepository: mockSearchRepo,
      ));
      await tester.pump();
      await tester.pump();

      expect(find.textContaining('connexion'), findsOneWidget);
    });
  });
}
