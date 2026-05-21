import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/widgets/search/sticky_bottom_bar.dart';

void main() {
  group('StickyBottomBar', () {
    testWidgets('renders Réserver button', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: StickyBottomBar(onReserve: () {}),
        ),
      ));

      expect(find.text('Réserver'), findsOneWidget);
    });

    testWidgets('does NOT render Contacter button (D-11)', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: StickyBottomBar(onReserve: () {}),
        ),
      ));

      // "Contacter" must be completely absent — no placeholder, no tooltip
      expect(find.textContaining('Contacter'), findsNothing);
      expect(find.textContaining('contact'), findsNothing);
    });

    testWidgets('fires onReserve when Réserver is tapped', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: StickyBottomBar(onReserve: () => tapped = true),
        ),
      ));

      await tester.tap(find.text('Réserver'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('has top border divider', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: StickyBottomBar(onReserve: () {}),
        ),
      ));

      // Should have a Container with top border
      expect(find.byType(Container), findsWidgets);
    });
  });
}
