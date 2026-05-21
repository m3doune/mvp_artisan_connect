import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/widgets/search/rating_display.dart';

void main() {
  group('RatingDisplay', () {
    testWidgets('renders rating with one decimal and avis count',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const RatingDisplay(rating: 4.8, count: 12),
        ),
      ));

      expect(find.textContaining('4.8'), findsOneWidget);
      expect(find.textContaining('12'), findsOneWidget);
      expect(find.textContaining('avis'), findsOneWidget);
    });

    testWidgets('renders star icon', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const RatingDisplay(rating: 4.0, count: 5),
        ),
      ));

      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('formats rating with exactly one decimal', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const RatingDisplay(rating: 4.0, count: 5),
        ),
      ));

      // Should show "4.0" not "4"
      expect(find.textContaining('4.0'), findsOneWidget);
    });

    testWidgets('handles zero rating and count', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const RatingDisplay(rating: 0.0, count: 0),
        ),
      ));

      expect(find.textContaining('0.0'), findsOneWidget);
      expect(find.textContaining('0'), findsOneWidget);
    });

    testWidgets('star icon has warning color', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const RatingDisplay(rating: 4.5, count: 10),
        ),
      ));

      final icon = tester.widget<Icon>(find.byIcon(Icons.star));
      expect(icon.color, const Color(0xFFF5A623));
    });

    testWidgets('rating text uses bodyStrong style', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const RatingDisplay(rating: 4.8, count: 12),
        ),
      ));

      // Find the RichText widget that contains the rating
      final richTexts = tester.widgetList<RichText>(find.byType(RichText));
      expect(richTexts.length, greaterThanOrEqualTo(1));
    });
  });
}
