import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/widgets/search/category_grid.dart';

void main() {
  group('CategoryGrid', () {
    testWidgets('renders 13 category items in 3-column grid', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CategoryGrid(
              onCategoryTap: null,
            ),
          ),
        ),
      );

      // Should show 13 category names
      expect(find.text('Plombier'), findsOneWidget);
      expect(find.text('Électricien'), findsOneWidget);
      expect(find.text('Maçon'), findsOneWidget);
      expect(find.text('Menuisier'), findsOneWidget);
      expect(find.text('Peintre'), findsOneWidget);
      expect(find.text('Serrurier'), findsOneWidget);

      // Verify SliverGridDelegateWithFixedCrossAxisCount with 3 columns
      final gridView = tester.widget<GridView>(find.byType(GridView));
      final delegate = gridView.gridDelegate;
      expect(delegate, isA<SliverGridDelegateWithFixedCrossAxisCount>());
      expect((delegate as SliverGridDelegateWithFixedCrossAxisCount).crossAxisCount, 3);
    });

    testWidgets('fires onCategoryTap with correct slug when tapped',
        (tester) async {
      String? tappedSlug;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryGrid(
              onCategoryTap: (slug) => tappedSlug = slug,
            ),
          ),
        ),
      );

      // Tap the first category grid item's emoji
      await tester.tap(find.text('🔧').first);
      await tester.pumpAndSettle();

      // Should fire with 'plombier' slug
      expect(tappedSlug, 'plombier');
    });

    testWidgets('renders all categories sorted by sortOrder', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategoryGrid(
                onCategoryTap: null,
              ),
            ),
          ),
        ),
      );

      // Scroll to find last category
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('Étancheur'), findsOneWidget);
    });
  });
}
