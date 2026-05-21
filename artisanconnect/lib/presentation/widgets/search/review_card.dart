import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/review.dart';
import 'rating_display.dart';

/// Review card for displaying a single review on the artisan detail screen.
///
/// Shows customer name, star rating, comment, tags pills, and optional
/// artisan response (indented with "Réponse de l'artisan:" prefix).
class ReviewCard extends StatelessWidget {
  final Review review;

  const ReviewCard({
    super.key,
    required this.review,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Customer name
          Text(
            '${review.customerFirstName} ${review.customerLastName}',
            style: AppTextStyles.title,
          ),
          const SizedBox(height: AppSpacing.xxs),
          // Rating stars
          RatingDisplay(rating: review.rating.toDouble(), count: 0),
          // Comment
          if (review.comment != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              review.comment!,
              style: AppTextStyles.body,
            ),
          ],
          // Tags
          if (review.tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: review.tags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    tag,
                    style: AppTextStyles.captionSm,
                  ),
                );
              }).toList(),
            ),
          ],
          // Artisan response
          if (review.artisanResponse != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.only(left: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Réponse de l'artisan:",
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.inkMuted,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    review.artisanResponse!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
