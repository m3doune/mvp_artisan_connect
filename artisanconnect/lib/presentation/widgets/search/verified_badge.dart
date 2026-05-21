import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';

/// Verified/Verified+ badge pill for artisan profile display.
///
/// - Vérifié+: green primary-15 bg, primary text, verified icon
/// - Vérifié: blue info-15 bg, info text, check_circle icon
/// - Neither: SizedBox.shrink()
class VerifiedBadge extends StatelessWidget {
  final bool isVerified;
  final bool isVerifiedPlus;

  const VerifiedBadge({
    super.key,
    required this.isVerified,
    required this.isVerifiedPlus,
  });

  @override
  Widget build(BuildContext context) {
    if (isVerifiedPlus) {
      return _buildBadge(
        text: 'Vérifié+',
        icon: Icons.verified,
        bgColor: AppColors.primary.withValues(alpha: 0.15),
        textColor: AppColors.primary,
      );
    }

    if (isVerified) {
      return _buildBadge(
        text: 'Vérifié',
        icon: Icons.check_circle,
        bgColor: AppColors.info.withValues(alpha: 0.15),
        textColor: AppColors.info,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildBadge({
    required String text,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 2),
          Text(
            text,
            style: AppTextStyles.captionSm.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
