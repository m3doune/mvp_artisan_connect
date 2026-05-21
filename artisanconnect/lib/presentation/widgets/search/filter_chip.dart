import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../common/haptic_mixin.dart';

/// Horizontal scrollable filter chip per UI-SPEC.
///
/// Shows emoji icon + label text. Default state: surface-2 bg, inkMuted text.
/// Active state: primary-20 bg, primary text.
/// Height: 32px, pill radius, horizontal padding xs (8px).
class SearchFilterChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isActive;
  final ValueChanged<bool> onChanged;

  const SearchFilterChip({
    super.key,
    required this.label,
    required this.emoji,
    required this.isActive,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isActive ? AppColors.primary20 : AppColors.surface2;
    final textColor = isActive ? AppColors.primary : AppColors.inkMuted;

    return GestureDetector(
      onTap: () {
        HapticFeedbackHelper.conditional(
          () => HapticFeedbackHelper.send(),
          context,
        );
        onChanged(!isActive);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$emoji $label',
              style: AppTextStyles.captionSm.copyWith(
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
