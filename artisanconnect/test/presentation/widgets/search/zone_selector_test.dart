import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/widgets/search/zone_selector.dart';

void main() {
  group('ZoneSelector', () {
    const selectedZone = 'Almadies';

    testWidgets('renders zone name when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ZoneSelector(
              zoneName: selectedZone,
              onChanged: null,
            ),
          ),
        ),
      );

      expect(find.text('Almadies'), findsOneWidget);
      expect(find.text('Sélectionner ma zone'), findsNothing);
    });

    testWidgets('shows fallback text when zoneName is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ZoneSelector(
              zoneName: null,
              onChanged: null,
            ),
          ),
        ),
      );

      expect(find.text('Sélectionner ma zone'), findsOneWidget);
    });

    testWidgets('shows fallback text when zoneName is empty', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ZoneSelector(
              zoneName: '',
              onChanged: null,
            ),
          ),
        ),
      );

      expect(find.text('Sélectionner ma zone'), findsOneWidget);
    });

    testWidgets('displays location_on icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ZoneSelector(
              zoneName: selectedZone,
              onChanged: null,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.location_on), findsOneWidget);
    });

    testWidgets('opens dropdown on tap when onChanged is provided',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ZoneSelector(
              zoneName: selectedZone,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      // Tap the zone selector
      await tester.tap(find.text('Almadies'));
      await tester.pumpAndSettle();

      // Should show dropdown with zone names — verify at least some are shown
      expect(find.text('Plateau'), findsWidgets);
    });

    testWidgets('calls onChanged when a zone is selected', (tester) async {
      String? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ZoneSelector(
              zoneName: selectedZone,
              onChanged: (zone) => result = zone,
            ),
          ),
        ),
      );

      // Tap the zone selector to open dropdown
      await tester.tap(find.text('Almadies'));
      await tester.pumpAndSettle();

      // Tap a zone in the dropdown
      await tester.tap(find.text('Médina').last);
      await tester.pumpAndSettle();

      expect(result, 'Médina');
    });

    testWidgets('is tappable via InkWell', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ZoneSelector(
              zoneName: selectedZone,
              onChanged: null,
            ),
          ),
        ),
      );

      expect(find.byType(InkWell), findsWidgets);
    });
  });
}
