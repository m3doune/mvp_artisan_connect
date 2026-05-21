import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/artisan_search_result.dart';
import '../../common/haptic_mixin.dart';

/// Compact artisan card for list displays per DESIGN.md §8.2.
///
/// Shows photo, name, rating, verified badge, category • zone,
/// displacement fee, and "Réserver" button.
class ArtisanCard extends StatelessWidget {
  final ArtisanSearchResult artisan;
  final VoidCallback? onTap;
  final VoidCallback? onReserve;

  const ArtisanCard({
    super.key,
    required this.artisan,
    this.onTap,
    this.onReserve,
  });

  @override
  Widget build(BuildContext context) {
    final fullName = [artisan.firstName, artisan.lastName]
        .where((n) => n != null && n.isNotEmpty)
        .join(' ');

    return Card(
      color: AppColors.surface1,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo + Name + Rating row
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.surface2,
                    backgroundImage: artisan.avatarUrl != null
                        ? NetworkImage(artisan.avatarUrl!)
                        : null,
                    child: artisan.avatarUrl == null
                        ? Text(
                            (artisan.firstName?.isNotEmpty == true
                                    ? artisan.firstName![0]
                                    : '') +
                                (artisan.lastName?.isNotEmpty == true
                                    ? artisan.lastName![0]
                                    : ''),
                            style: AppTextStyles.bodyStrong,
                          )
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Name + Rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                fullName,
                                style: AppTextStyles.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              '★ ${artisan.averageRating.toStringAsFixed(1)}',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        // Verified badge
                        if (artisan.isVerifiedPlus)
                          _VerifiedBadge(
                            text: 'Vérifié+',
                            icon: Icons.verified,
                            bgColor: AppColors.primary.withValues(alpha: 0.15),
                            textColor: AppColors.primary,
                          )
                        else if (artisan.isVerified)
                          _VerifiedBadge(
                            text: 'Vérifié',
                            icon: Icons.check_circle,
                            bgColor: AppColors.info.withValues(alpha: 0.15),
                            textColor: AppColors.info,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              // Category • Zone
              Text(
                '${artisan.primaryCategory ?? ''} • ${artisan.primaryZone ?? ''}',
                style: AppTextStyles.caption,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xxs),
              // Displacement fee
              if (artisan.minDisplacementFee != null)
                Text(
                  AppStrings.displacementFeeFormat.replaceFirst(
                    '{fee}',
                    formatFCFA(artisan.minDisplacementFee!),
                  ),
                  style: AppTextStyles.caption,
                ),
              // Réserver button
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onReserve != null
                      ? () {
                          HapticFeedbackHelper.conditional(
                            () => HapticFeedbackHelper.accept(),
                            context,
                          );
                          onReserve!();
                        }
                      : null,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    textStyle: AppTextStyles.bodyStrong,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Réserver'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small verified badge pill widget.
class _VerifiedBadge extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color bgColor;
  final Color textColor;

  const _VerifiedBadge({
    required this.text,
    required this.icon,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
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
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textColor,
              letterSpacing: 0.02,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
