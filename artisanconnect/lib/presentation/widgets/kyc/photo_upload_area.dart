import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/image_compressor.dart';

/// Dashed-border upload area with camera/gallery picker.
///
/// Shows a placeholder with camera icon when no photo is uploaded,
/// or a thumbnail preview with checkmark badge when uploaded.
class PhotoUploadArea extends StatelessWidget {
  final String title;
  final String hint;
  final bool isUploaded;
  final Uint8List? previewBytes;
  final VoidCallback onTap;
  final bool isLoading;
  final String? error;

  const PhotoUploadArea({
    super.key,
    required this.title,
    required this.hint,
    required this.isUploaded,
    this.previewBytes,
    required this.onTap,
    this.isLoading = false,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface1,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: error != null
                ? AppColors.danger
                : isUploaded
                    ? AppColors.primary
                    : AppColors.border,
            width: 2,
            style: isUploaded ? BorderStyle.solid : BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            if (isLoading)
              const SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (isUploaded && previewBytes != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Image.memory(
                      previewBytes!,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: AppColors.onPrimary,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    size: 40,
                    color: AppColors.inkMuted,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    title,
                    style: AppTextStyles.bodyStrong,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    hint,
                    style: AppTextStyles.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                error!,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.danger,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Shows a bottom sheet with camera/gallery options, compresses the picked
  /// image, and calls [onImagePicked] with the compressed bytes.
  static Future<void> showPickerAndCompress({
    required BuildContext context,
    required Function(Uint8List bytes) onImagePicked,
    Function(String error)? onError,
  }) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choisir depuis la galerie'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final result = await pickAndCompressImage(source: source);
      onImagePicked(result.compressedBytes);
    } catch (e) {
      onError?.call('Erreur lors de la sélection de l\'image');
    }
  }
}
