import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Haptic feedback helper with accessibility support (UI-11, UI-13).
///
/// All methods are static. Use `conditional()` to respect reduced motion
/// settings — it skips feedback when `MediaQuery.accessibleNavigationOf`
/// returns true.
class HapticFeedbackHelper {
  HapticFeedbackHelper._();

  /// Toggle interaction — medium impact.
  static void toggle() => HapticFeedback.mediumImpact();

  /// Accept action — light impact.
  static void accept() => HapticFeedback.lightImpact();

  /// Send action — selection click.
  static void send() => HapticFeedback.selectionClick();

  /// Error feedback — heavy impact.
  static void error() => HapticFeedback.heavyImpact();

  /// Confirmation — medium impact (closest built-in to [50,50,50] pattern).
  static void confirm() => HapticFeedback.mediumImpact();

  /// Fires [feedback] only when accessible navigation is NOT enabled.
  /// Respects reduced motion settings (UI-13).
  static void conditional(VoidCallback feedback, BuildContext context) {
    if (!MediaQuery.accessibleNavigationOf(context)) {
      feedback();
    }
  }
}
