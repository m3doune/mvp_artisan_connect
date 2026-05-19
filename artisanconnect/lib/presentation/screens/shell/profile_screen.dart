import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../di/auth_providers.dart';
import '../../common/haptic_mixin.dart';
import '../../widgets/primary_button.dart';

/// Profile tab screen — shows user info and sign-out button.
///
/// Watches authStateProvider for user data. On sign-out,
/// GoRouter redirect sends user back to /sign-in.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.navProfile)),
      body: authState.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Text(
            'Erreur: $e',
            style: AppTextStyles.body.copyWith(color: AppColors.danger),
          ),
        ),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Non connecté'));
          }
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
                vertical: AppSpacing.screenPaddingV,
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  // Avatar placeholder
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary10,
                    child: Text(
                      (user.firstName?.isNotEmpty ?? false)
                          ? user.firstName![0].toUpperCase()
                          : (user.email.isNotEmpty
                              ? user.email[0].toUpperCase()
                              : '?'),
                      style: AppTextStyles.display2.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Name
                  Text(
                    [user.firstName, user.lastName]
                            .where((s) => s != null && s.isNotEmpty)
                            .join(' ')
                            .isEmpty
                        ? user.email
                        : [user.firstName, user.lastName]
                            .where((s) => s != null && s.isNotEmpty)
                            .join(' '),
                    style: AppTextStyles.headline,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  // Email
                  Text(
                    user.email,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  // Role
                  Text(
                    user.role.name == 'customer' ? 'Client' : 'Artisan',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // Sign out button
                  PrimaryButton(
                    text: 'Déconnexion',
                    variant: ButtonVariant.secondary,
                    onPressed: () {
                      HapticFeedbackHelper.conditional(
                        () => HapticFeedbackHelper.error(),
                        context,
                      );
                      ref
                          .read(authNotifierProvider.notifier)
                          .signOut();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
