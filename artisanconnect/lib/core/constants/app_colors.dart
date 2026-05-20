import 'package:flutter/material.dart';

/// Color tokens for ArtisanConnect — dark mobile-first, kelly green accent.
/// Copied from theme.dart (repo root source of truth).
class AppColors {
  AppColors._();

  // Canvas
  static const canvas = Color(0xFF1A1A1A);
  static const surface = Color(0xFF131313);
  static const surface1 = Color(0xFF242424);
  static const surface2 = Color(0xFF2E2E2E);
  static const border = Color(0xFF3A3A3A);

  // Ink
  static const ink = Color(0xFFF5F5F5);
  static const inkMuted = Color(0xFFAAAAAA);
  static const inkDisabled = Color(0xFF666666);

  // Primary (Kelly Green)
  static const primary = Color(0xFF00C805);
  static const onPrimary = Color(0xFF000000);
  static const primaryHover = Color(0xFF00B504);
  static const primary10 = Color(0x1A00C805);
  static const primary20 = Color(0x3300C805);
  static const primaryContainer = primary;

  // Semantic
  static const danger = Color(0xFFFF5000);
  static const danger10 = Color(0x1AFF5000);
  static const warning = Color(0xFFF5A623);
  static const info = Color(0xFF3B82F6);
  static const neutral = Color(0xFFAAAAAA);

  // Status aliases
  static const success = primary;
  static const error = danger;
  static const pending = warning;
  static const offline = inkDisabled;

  // Chat
  static const chatBubbleSent = primary;
  static const chatBubbleReceived = surface2;
  static const chatWaveformSent = primary;
  static const chatWaveformReceived = inkMuted;
}
