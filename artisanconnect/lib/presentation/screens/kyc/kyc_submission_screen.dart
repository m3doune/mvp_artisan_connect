import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../di/kyc_providers.dart';
import '../../../di/providers.dart';
import '../../common/haptic_mixin.dart';
import '../../widgets/kyc/photo_upload_area.dart';
import '../../widgets/primary_button.dart';
import 'kyc_step_indicator.dart';

/// KYC submission screen — 3-step photo upload + optional diplomas.
///
/// Guides the artisan through uploading 3 required photos (ID, professional
/// card, selfie) and optional diploma photos. All photos are compressed
/// client-side and stored in memory until submit.
class KycSubmissionScreen extends ConsumerStatefulWidget {
  const KycSubmissionScreen({super.key});

  @override
  ConsumerState<KycSubmissionScreen> createState() =>
      _KycSubmissionScreenState();
}

class _KycSubmissionScreenState extends ConsumerState<KycSubmissionScreen> {
  int _currentStep = 0;
  bool _isSubmitting = false;
  String? _error;

  // Photo bytes (stored in memory until submit — D-06, D-08).
  Uint8List? _idPhotoBytes;
  Uint8List? _professionalCardBytes;
  Uint8List? _selfieBytes;
  final List<Uint8List> _diplomaPhotosBytes = [];

  // Loading states per photo.
  bool _loadingId = false;
  bool _loadingCard = false;
  bool _loadingSelfie = false;

  final _stepLabels = [
    'Photo de la pièce d\'identité',
    'Carte professionnelle',
    'Selfie (photo de visage)',
  ];

  final _stepHints = [
    'Bonne lumière, tous les coins visibles',
    'Recto visible, texte lisible',
    'Face à la caméra, fond neutre',
  ];

  bool get _allRequiredUploaded =>
      _idPhotoBytes != null &&
      _professionalCardBytes != null &&
      _selfieBytes != null;

  void _onPhotoPicked(int step, Uint8List bytes) {
    setState(() {
      switch (step) {
        case 0:
          _idPhotoBytes = bytes;
          _loadingId = false;
          break;
        case 1:
          _professionalCardBytes = bytes;
          _loadingCard = false;
          break;
        case 2:
          _selfieBytes = bytes;
          _loadingSelfie = false;
          break;
      }
    });

    // Advance to next step if not the last.
    if (step < 2) {
      setState(() {
        _currentStep = step + 1;
      });
    }
  }

  void _onTapUploadArea(int step) {
    setState(() {
      switch (step) {
        case 0:
          _loadingId = true;
          break;
        case 1:
          _loadingCard = true;
          break;
        case 2:
          _loadingSelfie = true;
          break;
      }
    });

    PhotoUploadArea.showPickerAndCompress(
      context: context,
      onImagePicked: (bytes) => _onPhotoPicked(step, bytes),
      onError: (error) {
        setState(() {
          _error = error;
          switch (step) {
            case 0:
              _loadingId = false;
              break;
            case 1:
              _loadingCard = false;
              break;
            case 2:
              _loadingSelfie = false;
              break;
          }
        });
      },
    );
  }

  Future<void> _submitKyc() async {
    if (!_allRequiredUploaded) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final repository = ref.read(kycRepositoryProvider);
      final nhost = ref.read(nhostClientProvider);
      final userId = nhost.auth.currentUser?.id;

      if (userId == null) {
        throw const AuthException('Utilisateur non connecté');
      }

      // For MVP: use userId as artisanId (artisan profile created in Plan 01).
      await repository.submitKyc(
        artisanId: userId,
        idPhotoKey: 'kyc/$userId/id_photo.jpg',
        professionalCardKey: 'kyc/$userId/professional_card.jpg',
        selfieKey: 'kyc/$userId/selfie.jpg',
        diplomaPhotosKeys: _diplomaPhotosBytes.isNotEmpty
            ? _diplomaPhotosBytes
                .asMap()
                .entries
                .map((e) => 'kyc/$userId/diploma_${e.key}.jpg')
                .toList()
            : null,
      );

      if (!mounted) return;

      // Navigate to KYC status screen (Plan 03).
      // For now, show success snackbar — navigation wired when status screen exists.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Documents envoyés avec succès'),
          backgroundColor: AppColors.primary,
        ),
      );

      // Pop back to profile for now (status screen created in Plan 03).
      Navigator.of(context).pop();
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isSubmitting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Une erreur est survenue. Veuillez réessayer.';
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vérification d\'identité'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.lg),

              // Step indicator.
              KycStepIndicator(
                currentStep: _currentStep,
                totalSteps: 3,
              ),

              const SizedBox(height: AppSpacing.xl),

              // Current step's photo upload area.
              PhotoUploadArea(
                title: _stepLabels[_currentStep],
                hint: _stepHints[_currentStep],
                isUploaded: _isStepUploaded(_currentStep),
                previewBytes: _getPreviewBytes(_currentStep),
                isLoading: _isStepLoading(_currentStep),
                onTap: () => _onTapUploadArea(_currentStep),
              ),

              const SizedBox(height: AppSpacing.md),

              // Optional diplomas section.
              _buildDiplomasSection(),

              // Error message.
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _error!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.danger,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              const Spacer(),

              // Navigation buttons.
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Column(
                  children: [
                    PrimaryButton(
                      text: _currentStep < 2 ? 'Continuer' : 'Soumettre',
                      isLoading: _isSubmitting,
                      onPressed: _canProceed()
                          ? _buildPrimaryAction()
                          : () {},
                    ),
                    if (_currentStep > 0) ...[
                      const SizedBox(height: AppSpacing.sm),
                      PrimaryButton(
                        text: 'Annuler',
                        variant: ButtonVariant.secondary,
                        onPressed: _isSubmitting
                            ? () {}
                            : () => Navigator.pop(context),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isStepUploaded(int step) {
    switch (step) {
      case 0:
        return _idPhotoBytes != null;
      case 1:
        return _professionalCardBytes != null;
      case 2:
        return _selfieBytes != null;
      default:
        return false;
    }
  }

  Uint8List? _getPreviewBytes(int step) {
    switch (step) {
      case 0:
        return _idPhotoBytes;
      case 1:
        return _professionalCardBytes;
      case 2:
        return _selfieBytes;
      default:
        return null;
    }
  }

  bool _isStepLoading(int step) {
    switch (step) {
      case 0:
        return _loadingId;
      case 1:
        return _loadingCard;
      case 2:
        return _loadingSelfie;
      default:
        return false;
    }
  }

  bool _canProceed() {
    if (_isSubmitting) return false;
    if (_currentStep < 2) return _isStepUploaded(_currentStep);
    return _allRequiredUploaded;
  }

  VoidCallback _buildPrimaryAction() {
    if (_currentStep < 2) {
      return () {
        HapticFeedbackHelper.conditional(
          () => HapticFeedbackHelper.accept(),
          context,
        );
        setState(() {
          _currentStep++;
        });
      };
    }
    return _submitKyc;
  }

  Widget _buildDiplomasSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Diplômes (optionnel)',
          style: AppTextStyles.bodyStrong.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (_diplomaPhotosBytes.isEmpty)
          GestureDetector(
            onTap: _addDiploma,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.border,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: AppColors.inkMuted, size: 20),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Ajouter un diplôme',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ..._diplomaPhotosBytes.asMap().entries.map(
                    (e) => Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: Image.memory(
                            e.value,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: -4,
                          right: -4,
                          child: GestureDetector(
                            onTap: () => _removeDiploma(e.key),
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: AppColors.danger,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              GestureDetector(
                onTap: _addDiploma,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.surface1,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(Icons.add, color: AppColors.inkMuted),
                ),
              ),
            ],
          ),
      ],
    );
  }

  void _addDiploma() {
    PhotoUploadArea.showPickerAndCompress(
      context: context,
      onImagePicked: (bytes) {
        setState(() {
          _diplomaPhotosBytes.add(bytes);
        });
      },
    );
  }

  void _removeDiploma(int index) {
    setState(() {
      _diplomaPhotosBytes.removeAt(index);
    });
  }
}
