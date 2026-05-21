import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../di/artisan_detail_providers.dart';
import '../../common/empty_state.dart';
import '../../widgets/search/rating_display.dart';
import '../../widgets/search/review_card.dart';
import '../../widgets/search/service_list_item.dart';
import '../../widgets/search/sticky_bottom_bar.dart';
import '../../widgets/search/verified_badge.dart';

/// Artisan detail screen showing full profile with bio, services,
/// zones, recent reviews, and a sticky bottom bar with "Réserver".
///
/// Route: /artisan/:id
/// Receives artisanId from GoRouter path parameter.
class ArtisanDetailScreen extends ConsumerWidget {
  final String artisanId;

  const ArtisanDetailScreen({
    super.key,
    required this.artisanId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync =
        ref.watch(artisanDetailRepositoryProvider).getArtisanDetail(artisanId);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.artisanDetailTitle),
      ),
      body: FutureBuilder(
        future: detailAsync,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || snapshot.data == null) {
            return EmptyState(
              icon: Icons.error_outline,
              title: 'Erreur',
              subtitle: AppStrings.networkError,
              actionLabel: 'Réessayer',
              onAction: () {
                // Force rebuild by creating a new Future
                ref.invalidate(artisanDetailRepositoryProvider);
              },
            );
          }

          final detail = snapshot.data!;
          final fullName = [
            detail.firstName,
            detail.lastName,
          ]
              .where((n) => n != null && n.isNotEmpty)
              .join(' ');

          return Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      // Photo + name + badge
                      Center(
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: AppColors.surface2,
                          backgroundImage: detail.avatarUrl != null
                              ? NetworkImage(detail.avatarUrl!)
                              : null,
                          child: detail.avatarUrl == null
                              ? const Icon(
                                  Icons.person,
                                  size: 48,
                                  color: AppColors.inkMuted,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              fullName.isNotEmpty ? fullName : 'Artisan',
                              style: AppTextStyles.display2,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            VerifiedBadge(
                              isVerified: detail.isVerified,
                              isVerifiedPlus: detail.isVerifiedPlus,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      // Rating
                      Center(
                        child: RatingDisplay(
                          rating: detail.averageRating,
                          count: detail.totalReviews,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Stats row
                      const Divider(
                        color: AppColors.border,
                        thickness: 1,
                        height: 0,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Center(
                                child: Text(
                                  AppStrings.yearsExperience
                                      .replaceFirst(
                                        '{N}',
                                        '${detail.yearsExperience ?? 0}',
                                      ),
                                  style: AppTextStyles.caption,
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 24,
                              color: AppColors.border,
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  AppStrings.statBookings.replaceFirst(
                                    '{N}',
                                    '${detail.totalCompletedJobs}',
                                  ),
                                  style: AppTextStyles.caption,
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 24,
                              color: AppColors.border,
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  AppStrings.statAcceptance.replaceFirst(
                                    '{N}',
                                    '100', // MVP: default acceptance rate
                                  ),
                                  style: AppTextStyles.caption,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(
                        color: AppColors.border,
                        thickness: 1,
                        height: 0,
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // À propos
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.aboutSection,
                              style: AppTextStyles.headline,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              detail.bio ?? AppStrings.noDescription,
                              style: AppTextStyles.body,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Services
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.servicesSection,
                              style: AppTextStyles.headline,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            if (detail.categories.isNotEmpty)
                              ...detail.categories.map(
                                (cat) => ServiceListItem(
                                  serviceName: cat,
                                  priceFCFA:
                                      detail.minDisplacementFee ?? 0,
                                ),
                              )
                            else
                              Text(
                                AppStrings.quotePrice,
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.inkMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Zone de service
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.serviceZoneSection,
                              style: AppTextStyles.headline,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: AppColors.inkMuted,
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                Expanded(
                                  child: Text(
                                    detail.zones.isNotEmpty
                                        ? detail.zones.join(', ')
                                        : 'Non spécifié',
                                    style: AppTextStyles.body,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Avis récents
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.recentReviewsSection,
                              style: AppTextStyles.headline,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            if (detail.recentReviews.isNotEmpty) ...[
                              ...detail.recentReviews.take(3).map(
                                    (r) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.xs,
                                      ),
                                      child: ReviewCard(review: r),
                                    ),
                                  ),
                              if (detail.recentReviews.length > 3)
                                TextButton(
                                  onPressed: () {
                                    // Show all reviews (future enhancement)
                                  },
                                  child: Text(
                                    '${AppStrings.seeAllReviews} →',
                                    style: AppTextStyles.bodyStrong.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                            ] else
                              Text(
                                'Aucun avis pour le moment',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.inkMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Space for sticky bottom bar
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
              // Sticky bottom bar
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: StickyBottomBar(
                  onReserve: () {
                    context.push(
                      '/booking/create?artisanId=$artisanId',
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
