import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:artisanconnect/core/theme/app_theme.dart';
import 'package:artisanconnect/core/constants/app_colors.dart';

/// Theme contract verification tests (UI-01, UI-02, UI-03).
/// Pure unit tests — no widget rendering needed.
void main() {
  group('AppTheme.dark', () {
    test('returns ThemeData with Brightness.dark (UI-01)', () {
      final theme = AppTheme.dark;
      expect(theme.brightness, Brightness.dark);
    });

    test('scaffoldBackgroundColor is canvas color (UI-01)', () {
      final theme = AppTheme.dark;
      expect(theme.scaffoldBackgroundColor, AppColors.canvas);
    });

    test('text styles use fontFamily Inter (UI-02)', () {
      final theme = AppTheme.dark;
      // Check bodyMedium which is the default body text style
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
      // Also verify headline
      expect(theme.textTheme.headlineMedium?.fontFamily, 'Inter');
    });

    test('elevated button theme uses primary color (UI-03)', () {
      final theme = AppTheme.dark;
      final buttonStyle = theme.elevatedButtonTheme.style;
      final bgColor = buttonStyle?.backgroundColor?.resolve({});
      expect(bgColor, AppColors.primary);
    });
  });

  group('AppColors', () {
    test('primary equals Color(0xFF00C805) — kelly green (UI-03)', () {
      expect(AppColors.primary, const Color(0xFF00C805));
    });

    test('canvas equals Color(0xFF1A1A1A) — dark background (UI-01)', () {
      expect(AppColors.canvas, const Color(0xFF1A1A1A));
    });

    test('danger equals Color(0xFFFF5000)', () {
      expect(AppColors.danger, const Color(0xFFFF5000));
    });
  });
}
