import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';

/// Star rating display component.
///
/// Shows "★ {rating} ({count} avis)" format per UI-SPEC.
/// Star icon in warning color (#F5A623), rating number in bodyStrong,
/// count in caption.
class RatingDisplay extends StatelessWidget {
  final double rating;
  final int count;

  const RatingDisplay({
    super.key,
    required this.rating,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star,
          color: AppColors.warning,
          size: 16,
        ),
        const SizedBox(width: AppSpacing.xxs),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: rating.toStringAsFixed(1),
                style: AppTextStyles.bodyStrong,
              ),
              TextSpan(
                text: ' ($count ${count > 1 ? 'avis' : 'avis'})',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
