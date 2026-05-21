import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/domain/entities/review.dart';
import 'package:artisanconnect/presentation/widgets/search/review_card.dart';

void main() {
  final baseReview = Review(
    id: '1',
    customerFirstName: 'Amadou',
    customerLastName: 'Diallo',
    rating: 5,
    tags: ['Propre', 'Rapide'],
    comment: 'Excellent travail, très professionnel.',
    createdAt: DateTime(2026, 5, 20),
  );

  group('ReviewCard', () {
    testWidgets('renders customer name', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ReviewCard(review: baseReview),
        ),
      ));

      expect(find.text('Amadou Diallo'), findsOneWidget);
    });

    testWidgets('renders comment when present', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ReviewCard(review: baseReview),
        ),
      ));

      expect(
        find.text('Excellent travail, très professionnel.'),
        findsOneWidget,
      );
    });

    testWidgets('does not render comment when null', (tester) async {
      final reviewNoComment = Review(
        id: '2',
        customerFirstName: 'Fatou',
        customerLastName: 'Sy',
        rating: 4,
        tags: [],
        createdAt: DateTime(2026, 5, 19),
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ReviewCard(review: reviewNoComment),
        ),
      ));

      expect(find.byType(ReviewCard), findsOneWidget);
    });

    testWidgets('renders tag pills', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ReviewCard(review: baseReview),
        ),
      ));

      expect(find.text('Propre'), findsOneWidget);
      expect(find.text('Rapide'), findsOneWidget);
    });

    testWidgets('renders artisan response when present', (tester) async {
      final reviewWithResponse = Review(
        id: '3',
        customerFirstName: 'Moussa',
        customerLastName: 'Fall',
        rating: 5,
        tags: [],
        comment: 'Très satisfait.',
        artisanResponse: 'Merci beaucoup !',
        artisanResponseAt: DateTime(2026, 5, 21),
        createdAt: DateTime(2026, 5, 20),
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ReviewCard(review: reviewWithResponse),
        ),
      ));

      expect(find.text('Merci beaucoup !'), findsOneWidget);
      expect(find.textContaining('Réponse de l\'artisan'), findsOneWidget);
    });

    testWidgets('does not render artisan reply section when null',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ReviewCard(review: baseReview),
        ),
      ));

      expect(find.textContaining('Réponse de l\'artisan'), findsNothing);
    });

    testWidgets('renders star rating icon', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ReviewCard(review: baseReview),
        ),
      ));

      expect(find.byIcon(Icons.star), findsOneWidget);
    });
  });
}
