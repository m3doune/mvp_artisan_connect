import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../di/auth_providers.dart';
import '../../common/haptic_mixin.dart';

/// Sign-in screen with Google OAuth button.
///
/// Shows app branding, subtitle, and a "Continuer avec Google" button.
/// Watches authStateProvider for loading/error states.
class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPaddingH,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.appTitle,
                  style: AppTextStyles.display2,
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  AppStrings.signInTitle,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.inkMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxxl),
                // Auth state handling
                authState.when(
                  loading: () => const CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                  error: (e, _) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Erreur: $e',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.danger,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _GoogleSignInButton(
                        onPressed: () => ref
                            .read(authNotifierProvider.notifier)
                            .signInWithGoogle(),
                      ),
                    ],
                  ),
                  data: (_) => const SizedBox.shrink(),
                ),
                // Google sign-in button (hidden during loading/error)
                if (!authState.isLoading && !authState.hasError) ...[
                  const SizedBox(height: AppSpacing.xl),
                  _GoogleSignInButton(
                    onPressed: () {
                      HapticFeedbackHelper.conditional(
                        () => HapticFeedbackHelper.accept(),
                        context,
                      );
                      ref
                          .read(authNotifierProvider.notifier)
                          .signInWithGoogle();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _GoogleSignInButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.login),
      label: const Text(AppStrings.signInButton),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        side: const BorderSide(color: AppColors.border),
      ),
    );
  }
}
