import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/common/empty_state.dart';

void main() {
  group('EmptyState', () {
    testWidgets('renders icon, title, and subtitle', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyState(
              icon: Icons.home_outlined,
              title: 'Test Title',
              subtitle: 'Test Subtitle',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.text('Test Title'), findsOneWidget);
      expect(find.text('Test Subtitle'), findsOneWidget);
    });

    testWidgets('renders action button when actionLabel is provided',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyState(
              title: 'Test Title',
              subtitle: 'Test Subtitle',
              actionLabel: 'Take Action',
              onAction: () {},
            ),
          ),
        ),
      );

      expect(find.text('Take Action'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('does not render action button when actionLabel is null',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyState(
              title: 'Test Title',
              subtitle: 'Test Subtitle',
              actionLabel: null,
              onAction: null,
            ),
          ),
        ),
      );

      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('text is centered', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyState(
              title: 'Test Title',
              subtitle: 'Test Subtitle',
            ),
          ),
        ),
      );

      final titleFinder = find.text('Test Title');
      final titleWidget = tester.widget<Text>(titleFinder);
      expect(titleWidget.textAlign, TextAlign.center);

      final subtitleFinder = find.text('Test Subtitle');
      final subtitleWidget = tester.widget<Text>(subtitleFinder);
      expect(subtitleWidget.textAlign, TextAlign.center);
    });
  });
}
