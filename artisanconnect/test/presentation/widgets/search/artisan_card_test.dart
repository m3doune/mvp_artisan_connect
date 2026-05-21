import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/domain/entities/artisan_search_result.dart';
import 'package:artisanconnect/presentation/widgets/search/artisan_card.dart';

void main() {
  final testArtisan = ArtisanSearchResult(
    id: '1',
    userId: 'u1',
    firstName: 'Moussa',
    lastName: 'Diallo',
    avatarUrl: null,
    isVerified: true,
    isVerifiedPlus: false,
    averageRating: 4.8,
    totalReviews: 12,
    primaryCategory: 'Plombier',
    primaryZone: 'Almadies',
    minDisplacementFee: 2000,
  );

  final testArtisanPlus = ArtisanSearchResult(
    id: '2',
    userId: 'u2',
    firstName: 'Fatou',
    lastName: 'Sy',
    avatarUrl: null,
    isVerified: false,
    isVerifiedPlus: true,
    averageRating: 4.9,
    totalReviews: 24,
    primaryCategory: 'Électricien',
    primaryZone: 'Médina',
    minDisplacementFee: 1500,
  );

  Widget buildTestWidget(ArtisanSearchResult artisan,
      {VoidCallback? onTap, VoidCallback? onReserve}) {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ArtisanCard(
            artisan: artisan,
            onTap: onTap,
            onReserve: onReserve,
          ),
        ),
      ),
    );
  }

  group('ArtisanCard', () {
    testWidgets('renders artisan name', (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisan));

      expect(find.text('Moussa Diallo'), findsOneWidget);
    });

    testWidgets('renders rating with star', (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisan));

      expect(find.textContaining('4.8'), findsOneWidget);
    });

    testWidgets('renders verified badge when artisan is verified',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisan));

      expect(find.text('Vérifié'), findsOneWidget);
    });

    testWidgets('renders verified+ badge when artisan is verifiedPlus',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisanPlus));

      expect(find.text('Vérifié+'), findsOneWidget);
    });

    testWidgets('renders category and zone', (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisan));

      expect(find.textContaining('Plombier'), findsOneWidget);
      expect(find.textContaining('Almadies'), findsOneWidget);
    });

    testWidgets('renders displacement fee', (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisan));

      // Match with or without non-breaking space locale formatting
      expect(find.textContaining('FCFA'), findsOneWidget);
    });

    testWidgets('renders Réserver button', (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisan));

      expect(find.text('Réserver'), findsOneWidget);
    });

    testWidgets('fires onReserve when Réserver tapped', (tester) async {
      bool reserved = false;
      await tester.pumpWidget(buildTestWidget(
        testArtisan,
        onReserve: () => reserved = true,
      ));

      await tester.tap(find.text('Réserver'));
      await tester.pumpAndSettle();

      expect(reserved, isTrue);
    });

    testWidgets('renders avatar with CircleAvatar', (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisan));

      expect(find.byType(CircleAvatar), findsOneWidget);
    });

    testWidgets('handles null avatar gracefully', (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisan));

      // Should not crash — CircleAvatar with no image shows initials
      expect(find.byType(CircleAvatar), findsOneWidget);
    });

    testWidgets('card has surface-1 background', (tester) async {
      await tester.pumpWidget(buildTestWidget(testArtisan));

      // ArtisanCard uses a Card widget with surface-1 color
      final card = tester.widget<Card>(find.byType(Card));
      expect(card.color, const Color(0xFF242424));
    });
  });
}
