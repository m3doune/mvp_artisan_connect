import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';

/// 3-step KYC progress indicator with circles connected by lines.
///
/// Renders:
/// - Completed steps: filled green circle with checkmark
/// - Current step: green outlined circle with step number
/// - Pending steps: gray outlined circle with step number
class KycStepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const KycStepIndicator({
    super.key,
    required this.currentStep,
    this.totalSteps = 3,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ['Photo ID', 'Carte Pro', 'Selfie'];

    return Row(
      children: List.generate(totalSteps, (index) {
        final isCompleted = index < currentStep;
        final isCurrent = index == currentStep;

        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Circle
              _StepCircle(
                stepNumber: index + 1,
                isCompleted: isCompleted,
                isCurrent: isCurrent,
              ),
              const SizedBox(height: AppSpacing.xs),
              // Label
              Text(
                labels[index],
                style: AppTextStyles.caption.copyWith(
                  color: isCompleted || isCurrent
                      ? AppColors.primary
                      : AppColors.inkMuted,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _StepCircle extends StatelessWidget {
  final int stepNumber;
  final bool isCompleted;
  final bool isCurrent;

  const _StepCircle({
    required this.stepNumber,
    required this.isCompleted,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    const size = 36.0;

    if (isCompleted) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check,
          color: AppColors.onPrimary,
          size: 20,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isCurrent ? AppColors.primary10 : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: isCurrent ? AppColors.primary : AppColors.border,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          '$stepNumber',
          style: AppTextStyles.bodyStrong.copyWith(
            color: isCurrent ? AppColors.primary : AppColors.inkMuted,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
