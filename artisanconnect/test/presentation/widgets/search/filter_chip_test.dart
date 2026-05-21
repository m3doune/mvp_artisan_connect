import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/widgets/search/filter_chip.dart';

void main() {
  group('SearchFilterChip', () {
    testWidgets('renders label text', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SearchFilterChip(
            label: 'Note ⭐ 4.0+',
            emoji: '⭐',
            isActive: false,
            onChanged: (_) {},
          ),
        ),
      ));

      expect(find.textContaining('Note'), findsOneWidget);
    });

    testWidgets('shows inactive visual state by default', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SearchFilterChip(
            label: 'Note',
            emoji: '⭐',
            isActive: false,
            onChanged: (_) {},
          ),
        ),
      ));

      // Find the Container that wraps the chip
      final containers = tester.widgetList<Container>(find.byType(Container));
      // The GestureDetector child Container should have the decoration
      Container? chipContainer;
      for (final c in containers) {
        if (c.decoration is BoxDecoration) {
          final bd = c.decoration as BoxDecoration;
          if (bd.color == const Color(0xFF2E2E2E)) {
            chipContainer = c;
            break;
          }
        }
      }

      expect(chipContainer, isNotNull,
          reason: 'Expected a Container with surface-2 (#2E2E2E) background');
    });

    testWidgets('shows active visual state when isActive is true',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SearchFilterChip(
            label: 'Note',
            emoji: '⭐',
            isActive: true,
            onChanged: (_) {},
          ),
        ),
      ));

      // Find the Container with primary-20 background
      final containers = tester.widgetList<Container>(find.byType(Container));
      Container? chipContainer;
      for (final c in containers) {
        if (c.decoration is BoxDecoration) {
          final bd = c.decoration as BoxDecoration;
          if (bd.color == const Color(0x3300C805)) {
            chipContainer = c;
            break;
          }
        }
      }

      expect(chipContainer, isNotNull,
          reason:
              'Expected a Container with primary-20 (#3300C805) background');
    });

    testWidgets('fires onChanged with new state when tapped', (tester) async {
      bool? newState;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SearchFilterChip(
            label: 'Note',
            emoji: '⭐',
            isActive: false,
            onChanged: (value) => newState = value,
          ),
        ),
      ));

      await tester.tap(find.byType(SearchFilterChip));
      await tester.pumpAndSettle();

      // onChanged should fire with !isActive (i.e., true)
      expect(newState, isTrue);
    });

    testWidgets('fires onChanged with false when active chip is tapped',
        (tester) async {
      bool? newState;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SearchFilterChip(
            label: 'Note',
            emoji: '⭐',
            isActive: true,
            onChanged: (value) => newState = value,
          ),
        ),
      ));

      await tester.tap(find.byType(SearchFilterChip));
      await tester.pumpAndSettle();

      // onChanged should fire with !isActive (i.e., false)
      expect(newState, isFalse);
    });

    testWidgets('has pill borderRadius', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SearchFilterChip(
            label: 'Note',
            emoji: '⭐',
            isActive: false,
            onChanged: (_) {},
          ),
        ),
      ));

      final containers = tester.widgetList<Container>(find.byType(Container));
      Container? chipContainer;
      for (final c in containers) {
        if (c.decoration is BoxDecoration) {
          final bd = c.decoration as BoxDecoration;
          if (bd.borderRadius != null) {
            chipContainer = c;
            break;
          }
        }
      }

      expect(chipContainer, isNotNull,
          reason: 'Expected a Container with borderRadius');
    });

    testWidgets('renders emoji text', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SearchFilterChip(
            label: 'Note',
            emoji: '⭐',
            isActive: false,
            onChanged: (_) {},
          ),
        ),
      ));

      expect(find.textContaining('⭐'), findsOneWidget);
    });
  });
}
