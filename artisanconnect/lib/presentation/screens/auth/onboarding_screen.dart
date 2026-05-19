import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../di/providers.dart';
import '../../../domain/entities/user_role.dart';
import '../../common/haptic_mixin.dart';
import '../../widgets/input_field.dart';
import '../../widgets/primary_button.dart';

/// Onboarding form for new users.
///
/// Collects phone, first name, last name, and role selection.
/// Creates profile via GraphQL mutation on submit.
/// After success, GoRouter redirect automatically navigates to /home.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  UserRole _selectedRole = UserRole.customer;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erreur: utilisateur non authentifié'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
        return;
      }

      final profileRepo = ref.read(profileRepositoryProvider);
      await profileRepo.createProfile(
        userId: user.id,
        phone: _phoneController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        role: _selectedRole,
      );

      // Confirmation haptic on successful profile creation
      if (mounted) {
        HapticFeedbackHelper.confirm();
        // GoRouter redirect will automatically navigate to /home
        // since phone is now non-null (hasCompletedOnboarding = true)
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.onboardingTitle),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPaddingH,
            vertical: AppSpacing.screenPaddingV,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InputField(
                  label: AppStrings.onboardingPhone,
                  controller: _phoneController,
                  validator: validatePhone,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone,
                ),
                const SizedBox(height: AppSpacing.md),
                InputField(
                  label: AppStrings.onboardingFirstName,
                  controller: _firstNameController,
                  validator: validateName,
                  keyboardType: TextInputType.name,
                ),
                const SizedBox(height: AppSpacing.md),
                InputField(
                  label: AppStrings.onboardingLastName,
                  controller: _lastNameController,
                  validator: validateName,
                  keyboardType: TextInputType.name,
                ),
                const SizedBox(height: AppSpacing.lg),
                // Role selection
                Text(
                  AppStrings.onboardingRole,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: _RoleButton(
                        label: AppStrings.roleCustomer,
                        isSelected: _selectedRole == UserRole.customer,
                        onTap: () =>
                            setState(() => _selectedRole = UserRole.customer),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _RoleButton(
                        label: AppStrings.roleArtisan,
                        isSelected: _selectedRole == UserRole.artisan,
                        onTap: () =>
                            setState(() => _selectedRole = UserRole.artisan),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  text: AppStrings.onboardingContinue,
                  onPressed: _submit,
                  isLoading: _isSubmitting,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? AppColors.primary10 : Colors.transparent,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      ),
      child: Text(
        label,
        style: AppTextStyles.bodyStrong.copyWith(
          color: isSelected ? AppColors.primary : AppColors.ink,
        ),
      ),
    );
  }
}
