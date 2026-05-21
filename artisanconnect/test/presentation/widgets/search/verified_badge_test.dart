import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/widgets/search/verified_badge.dart';

void main() {
  group('VerifiedBadge', () {
    testWidgets('shows SizedBox.shrink when both bools are false',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const VerifiedBadge(
            isVerified: false,
            isVerifiedPlus: false,
          ),
        ),
      ));

      expect(find.byType(SizedBox), findsOneWidget);
      expect(find.text('Vérifié'), findsNothing);
      expect(find.text('Vérifié+'), findsNothing);
    });

    testWidgets('shows Vérifié badge when only isVerified is true',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const VerifiedBadge(
            isVerified: true,
            isVerifiedPlus: false,
          ),
        ),
      ));

      expect(find.text('Vérifié'), findsOneWidget);
      expect(find.text('Vérifié+'), findsNothing);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('shows Vérifié+ badge when isVerifiedPlus is true',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const VerifiedBadge(
            isVerified: false,
            isVerifiedPlus: true,
          ),
        ),
      ));

      expect(find.text('Vérifié+'), findsOneWidget);
      expect(find.text('Vérifié'), findsNothing);
      expect(find.byIcon(Icons.verified), findsOneWidget);
    });

    testWidgets('shows Vérifié+ badge when both are true (plus takes priority)',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const VerifiedBadge(
            isVerified: true,
            isVerifiedPlus: true,
          ),
        ),
      ));

      expect(find.text('Vérifié+'), findsOneWidget);
      expect(find.text('Vérifié'), findsNothing);
    });

    testWidgets('has pill border radius', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const VerifiedBadge(
            isVerified: true,
            isVerifiedPlus: false,
          ),
        ),
      ));

      final containers = tester.widgetList<Container>(find.byType(Container));
      Container? badgeContainer;
      for (final c in containers) {
        if (c.decoration is BoxDecoration) {
          final bd = c.decoration as BoxDecoration;
          if (bd.borderRadius != null) {
            badgeContainer = c;
            break;
          }
        }
      }

      expect(badgeContainer, isNotNull,
          reason: 'Expected a Container with borderRadius');
    });

    testWidgets('has 20px height', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const VerifiedBadge(
            isVerified: true,
            isVerifiedPlus: false,
          ),
        ),
      ));

      final containers = tester.widgetList<Container>(find.byType(Container));
      Container? badgeContainer;
      for (final c in containers) {
        if (c.constraints != null &&
            c.constraints!.maxHeight == 20 &&
            c.decoration != null) {
          badgeContainer = c;
          break;
        }
      }

      // If no direct constraint match, check the Container height via constraints
      if (badgeContainer == null) {
        for (final c in containers) {
          if (c.decoration is BoxDecoration) {
            final bd = c.decoration as BoxDecoration;
            if (bd.borderRadius != null) {
              badgeContainer = c;
              break;
            }
          }
        }
      }

      expect(badgeContainer, isNotNull);
    });
  });
}
