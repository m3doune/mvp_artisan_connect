import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../di/auth_providers.dart';
import '../../common/haptic_mixin.dart';

/// Sign-in screen with centered login layout.
///
/// Shows app logo, "Bienvenue" title, tagline, Google sign-in button,
/// and a footer link for new account registration.
class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Subtle background gradient accents
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Main content
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPaddingH,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.handyman_outlined,
                        size: 48,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Title
                    const Text(
                      AppStrings.onboardingTitle,
                      style: AppTextStyles.display1,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    // Subtitle
                    Text(
                      AppStrings.signInTagline,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.inkMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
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
                    // Google sign-in button
                    if (!authState.isLoading && !authState.hasError)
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
                ),
              ),
            ),
            // Footer
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.lg,
              child: Center(
                child: Text.rich(
                  TextSpan(
                    text: AppStrings.signInFooterPrefix,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.inkMuted,
                    ),
                    children: [
                      TextSpan(
                        text: AppStrings.signInFooterLink,
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: AppColors.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryContainer,
          foregroundColor: AppColors.surface,
          textStyle: AppTextStyles.title,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google logo
            CustomPaint(
              size: const Size(18, 18),
              painter: _GoogleLogoPainter(),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Text(AppStrings.signInButton),
          ],
        ),
      ),
    );
  }
}

/// Paints the Google "G" logo with the four official colors.
class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final thickness = r * 0.45;

    // Draw the "G" shape using four colored arcs
    // Blue: top-right (12 o'clock to 3 o'clock, extended)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      -1.57, // -π/2
      2.36,  // ~3π/4
      false,
      Paint()
        ..color = const Color(0xFF4285F4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.butt,
    );

    // Red: top-left (9 o'clock to 12 o'clock)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      0.79, // π/4
      2.36,
      false,
      Paint()
        ..color = const Color(0xFFEA4335)
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.butt,
    );

    // Yellow: bottom-left (6 o'clock to 9 o'clock)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      2.36,
      2.36,
      false,
      Paint()
        ..color = const Color(0xFFFBBC05)
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.butt,
    );

    // Green: bottom-right (3 o'clock to 6 o'clock)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      3.93,
      2.36,
      false,
      Paint()
        ..color = const Color(0xFF34A853)
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.butt,
    );

    // White center to create the "G" cutout
    canvas.drawCircle(
      center,
      r - thickness / 2 - 0.5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
