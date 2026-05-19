import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_theme.dart';
import '../common/haptic_mixin.dart';

/// Button variant for PrimaryButton.
enum ButtonVariant { primary, secondary, danger }

/// Pill-shaped button per DESIGN.md section 8.1.
///
/// Supports three variants: primary (green fill), secondary (outlined),
/// and danger (orange fill). Shows a loading spinner when isLoading is true.
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final ButtonVariant variant;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.variant = ButtonVariant.primary,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    final Color fgColor;
    final BorderSide? side;

    switch (variant) {
      case ButtonVariant.primary:
        bgColor = AppColors.primary;
        fgColor = AppColors.onPrimary;
        side = null;
      case ButtonVariant.secondary:
        bgColor = Colors.transparent;
        fgColor = AppColors.ink;
        side = const BorderSide(color: AppColors.border);
      case ButtonVariant.danger:
        bgColor = AppColors.danger;
        fgColor = AppColors.ink;
        side = null;
    }

    return ElevatedButton(
      onPressed: isLoading
          ? null
          : () {
              HapticFeedbackHelper.conditional(
                () => HapticFeedbackHelper.accept(),
                context,
              );
              onPressed();
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: fgColor,
        side: side,
        textStyle: AppTextStyles.bodyStrong,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        elevation: 0,
      ),
      child: isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: variant == ButtonVariant.primary
                    ? AppColors.onPrimary
                    : AppColors.primary,
              ),
            )
          : Text(text),
    );
  }
}
