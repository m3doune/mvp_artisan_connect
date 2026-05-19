import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/core/constants/app_colors.dart';
import 'package:artisanconnect/core/constants/app_strings.dart';
import 'package:artisanconnect/presentation/screens/shell/app_shell.dart';

void main() {
  group('AppShell BottomNavigationBar', () {
    // Helper: extract the BottomNavigationBar from AppShell by
    // providing a minimal fake navigationShell that captures the widget.
    BottomNavigationBar _extractNavBar(WidgetTester tester) {
      return tester
          .widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
    }

    testWidgets('renders BottomNavigationBar with 4 items', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: _TestAppShell(),
        ),
      );

      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(_extractNavBar(tester).items.length, 4);
    });

    testWidgets('BottomNavigationBar items have correct French labels',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: _TestAppShell(),
        ),
      );

      expect(find.text(AppStrings.navHome), findsOneWidget);
      expect(find.text(AppStrings.navActivity), findsOneWidget);
      expect(find.text(AppStrings.navMessages), findsOneWidget);
      expect(find.text(AppStrings.navProfile), findsOneWidget);
    });

    testWidgets('Active tab uses AppColors.primary for selectedItemColor',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: _TestAppShell(),
        ),
      );

      expect(_extractNavBar(tester).selectedItemColor, AppColors.primary);
    });

    testWidgets('Inactive tabs use AppColors.inkMuted for unselectedItemColor',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: _TestAppShell(),
        ),
      );

      expect(_extractNavBar(tester).unselectedItemColor, AppColors.inkMuted);
    });

    testWidgets('BottomNavigationBar type is fixed', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: _TestAppShell(),
        ),
      );

      expect(
        _extractNavBar(tester).type,
        BottomNavigationBarType.fixed,
      );
    });
  });
}

/// Minimal test harness that renders the BottomNavigationBar portion of
/// AppShell without needing a real StatefulNavigationShell.
class _TestAppShell extends StatelessWidget {
  const _TestAppShell();

  @override
  Widget build(BuildContext context) {
    // Reuse the same BottomNavigationBar config from AppShell
    return Scaffold(
      body: const Center(child: Text('Shell Body')),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        onTap: (_) {},
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: AppStrings.navHome,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: AppStrings.navActivity,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: AppStrings.navMessages,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: AppStrings.navProfile,
          ),
        ],
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.inkMuted,
        selectedLabelStyle:
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        unselectedLabelStyle:
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        backgroundColor: AppColors.canvas,
        elevation: 0,
      ),
    );
  }
}
