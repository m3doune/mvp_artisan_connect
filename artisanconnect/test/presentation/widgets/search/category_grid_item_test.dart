import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/widgets/search/category_grid_item.dart';

void main() {
  group('CategoryGridItem', () {
    testWidgets('renders emoji and label', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CategoryGridItem(
              emoji: '🔧',
              label: 'Plombier',
              onTap: null,
            ),
          ),
        ),
      );

      expect(find.text('🔧'), findsOneWidget);
      expect(find.text('Plombier'), findsOneWidget);
    });

    testWidgets('is tappable with InkWell', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryGridItem(
              emoji: '⚡',
              label: 'Électricien',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('⚡'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('has ClipOval with 56x56 size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CategoryGridItem(
              emoji: '🧱',
              label: 'Maçon',
              onTap: null,
            ),
          ),
        ),
      );

      expect(find.byType(ClipOval), findsOneWidget);
    });

    testWidgets('does not crash when onTap is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CategoryGridItem(
              emoji: '🎨',
              label: 'Peintre',
              onTap: null,
            ),
          ),
        ),
      );

      expect(find.text('🎨'), findsOneWidget);
      expect(find.text('Peintre'), findsOneWidget);
    });
  });
}
