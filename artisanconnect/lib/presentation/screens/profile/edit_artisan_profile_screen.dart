import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../di/artisan_providers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/profile/category_chip_selector.dart';
import '../../widgets/profile/zone_multi_select.dart';
import '../../widgets/profile/payment_method_checkboxes.dart';
import '../../widgets/profile/profile_photo_upload.dart';
import '../kyc/kyc_submission_screen.dart';

/// Profile edit screen — "Devenir Artisan".
///
/// Scrollable form with all required fields for artisan activation.
/// All UI text in French. Dark theme.
class EditArtisanProfileScreen extends ConsumerStatefulWidget {
  const EditArtisanProfileScreen({super.key});

  @override
  ConsumerState<EditArtisanProfileScreen> createState() =>
      _EditArtisanProfileScreenState();
}

class _EditArtisanProfileScreenState
    extends ConsumerState<EditArtisanProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  final _feeController = TextEditingController();

  int _yearsExperience = 0;
  List<String> _selectedCategoryIds = [];
  List<String> _selectedZoneIds = [];
  List<String> _selectedPaymentMethods = [];
  File? _selectedPhoto;

  bool _isSaving = false;

  String? _bioError;
  String? _experienceError;
  String? _feeError;
  String? _paymentError;

  @override
  void dispose() {
    _bioController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    if (_bioController.text.trim().isEmpty) return false;
    if (_selectedCategoryIds.isEmpty) return false;
    if (_selectedZoneIds.isEmpty) return false;
    if (_selectedPaymentMethods.isEmpty) return false;
    return true;
  }

  Future<void> _saveProfile() async {
    // Validate
    setState(() {
      _bioError = null;
      _experienceError = null;
      _feeError = null;
      _paymentError = null;
    });

    final bio = _bioController.text.trim();
    if (bio.isEmpty) {
      setState(() => _bioError = AppStrings.errorBioRequired);
      return;
    }
    if (bio.length > 200) {
      setState(() => _bioError = AppStrings.errorBioTooLong);
      return;
    }
    if (_yearsExperience < 0 || _yearsExperience > 50) {
      setState(() => _experienceError = AppStrings.errorExperienceInvalid);
      return;
    }
    final feeText = _feeController.text.trim();
    final fee = feeText.isEmpty ? 0 : int.tryParse(feeText);
    if (fee == null || fee < 0) {
      setState(() => _feeError = AppStrings.errorFeeInvalid);
      return;
    }
    if (_selectedPaymentMethods.isEmpty) {
      setState(() => _paymentError = AppStrings.errorPaymentRequired);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final repo = ref.read(artisanRepositoryProvider);
      // TODO: Get current user ID from auth state — wire in Plan 02
      const placeholderUserId = '00000000-0000-0000-0000-000000000000';

      await repo.createProfile(
        userId: placeholderUserId,
        bio: bio,
        yearsExperience: _yearsExperience,
        minDisplacementFee: fee,
        paymentMethods: _selectedPaymentMethods,
        categoryIds: _selectedCategoryIds,
        zoneIds: _selectedZoneIds,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.profileSaved),
            backgroundColor: AppColors.primary,
          ),
        );
        // Navigate to KYC submission screen.
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => KycSubmissionScreen(
              artisanId: placeholderUserId,
            ),
          ),
        );
      }
    } on ValidationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.profileSaveError}: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _incrementExperience() {
    if (_yearsExperience < 50) {
      setState(() => _yearsExperience++);
    }
  }

  void _decrementExperience() {
    if (_yearsExperience > 0) {
      setState(() => _yearsExperience--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text(AppStrings.becomeArtisanTitle),
        centerTitle: true,
        backgroundColor: AppColors.canvas,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile photo
              Center(
                child: ProfilePhotoUpload(
                  selectedPhoto: _selectedPhoto,
                  onPhotoSelected: (file) {
                    setState(() => _selectedPhoto = file);
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Bio
              Text(
                AppStrings.bioLabel,
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                controller: _bioController,
                maxLines: 4,
                maxLength: 200,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontFamily: 'Inter',
                  fontSize: 15,
                ),
                decoration: InputDecoration(
                  hintText: AppStrings.bioPlaceholder,
                  filled: true,
                  fillColor: AppColors.surface2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.danger),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(
                      color: AppColors.danger,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  counterText:
                      '${_bioController.text.length}${AppStrings.bioCounter}',
                  errorText: _bioError,
                ),
                onChanged: (_) => setState(() {
                  _bioError = null;
                }),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Years experience
              Text(
                AppStrings.yearsExperienceLabel,
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ExperienceButton(
                    icon: Icons.remove,
                    onTap: _decrementExperience,
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  SizedBox(
                    width: 60,
                    child: Text(
                      '$_yearsExperience',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.display2.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  _ExperienceButton(
                    icon: Icons.add,
                    onTap: _incrementExperience,
                  ),
                ],
              ),
              if (_experienceError != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    _experienceError!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontFamily: 'Inter',
                      fontSize: 13,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),

              // Categories
              CategoryChipSelector(
                selectedCategoryIds: _selectedCategoryIds,
                onChanged: (ids) {
                  setState(() {
                    _selectedCategoryIds = ids;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // Zones
              ZoneMultiSelect(
                selectedZoneIds: _selectedZoneIds,
                onChanged: (ids) {
                  setState(() {
                    _selectedZoneIds = ids;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // Displacement fee
              Text(
                AppStrings.displacementFeeLabel,
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                controller: _feeController,
                keyboardType: const TextInputType.numberWithOptions(),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(
                  color: AppColors.ink,
                  fontFamily: 'Inter',
                  fontSize: 15,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surface2,
                  suffixText: AppStrings.fcfaSuffix,
                  suffixStyle: const TextStyle(
                    color: AppColors.inkMuted,
                    fontFamily: 'Inter',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.danger),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(
                      color: AppColors.danger,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  errorText: _feeError,
                ),
                onChanged: (_) => setState(() => _feeError = null),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Payment methods
              PaymentMethodCheckboxes(
                selectedMethods: _selectedPaymentMethods,
                onChanged: (methods) {
                  setState(() {
                    _selectedPaymentMethods = methods;
                    _paymentError = null;
                  });
                },
                errorText: _paymentError,
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Save button
              PrimaryButton(
                text: AppStrings.saveButton,
                isLoading: _isSaving,
                onPressed: _isFormValid ? _saveProfile : () {},
                variant: _isFormValid
                    ? ButtonVariant.primary
                    : ButtonVariant.secondary,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stepper button for experience counter.
class _ExperienceButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ExperienceButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface2,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.primary, size: 24),
      ),
    );
  }
}
