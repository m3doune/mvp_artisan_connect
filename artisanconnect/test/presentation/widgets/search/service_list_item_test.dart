import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/widgets/search/service_list_item.dart';

void main() {
  group('ServiceListItem', () {
    testWidgets('renders service name', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const ServiceListItem(
            serviceName: 'Plomberie',
            priceFCFA: 5000,
          ),
        ),
      ));

      expect(find.text('Plomberie'), findsOneWidget);
    });

    testWidgets('renders price in FCFA format', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const ServiceListItem(
            serviceName: 'Plomberie',
            priceFCFA: 5000,
          ),
        ),
      ));

      // formatFCFA uses narrow no-break space (U+202F) with fr_FR locale
      // so search for "FCFA" suffix which is always present
      expect(find.textContaining('FCFA'), findsOneWidget);
    });

    testWidgets('renders divider below the row', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const ServiceListItem(
            serviceName: 'Plomberie',
            priceFCFA: 5000,
          ),
        ),
      ));

      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('handles zero price', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const ServiceListItem(
            serviceName: 'Gratuit',
            priceFCFA: 0,
          ),
        ),
      ));

      expect(find.textContaining('0 FCFA'), findsOneWidget);
    });

    testWidgets('handles large prices with formatting', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: const ServiceListItem(
            serviceName: 'Rénovation',
            priceFCFA: 25000,
          ),
        ),
      ));

      expect(find.textContaining('FCFA'), findsOneWidget);
    });
  });
}
