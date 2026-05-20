import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';

/// Profile photo upload widget.
///
/// Circular 80px placeholder with camera icon.
/// Tapping opens image picker (camera or gallery).
/// Stores the picked file path temporarily — actual upload to Nhost
/// Storage happens in Plan 02 (KYC plan).
class ProfilePhotoUpload extends StatefulWidget {
  final File? selectedPhoto;
  final ValueChanged<File?> onPhotoSelected;

  const ProfilePhotoUpload({
    super.key,
    this.selectedPhoto,
    required this.onPhotoSelected,
  });

  @override
  State<ProfilePhotoUpload> createState() => _ProfilePhotoUploadState();
}

class _ProfilePhotoUploadState extends State<ProfilePhotoUpload> {
  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 80,
    );
    if (image != null) {
      widget.onPhotoSelected(File(image.path));
    }
    if (mounted) Navigator.pop(context);
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.profilePhotoHint,
                  style: AppTextStyles.headline,
                ),
                const SizedBox(height: AppSpacing.lg),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: AppColors.primary),
                  title: const Text(
                    'Prendre une photo',
                    style: TextStyle(color: AppColors.ink, fontFamily: 'Inter'),
                  ),
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: AppColors.primary),
                  title: const Text(
                    'Choisir depuis la galerie',
                    style: TextStyle(color: AppColors.ink, fontFamily: 'Inter'),
                  ),
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                if (widget.selectedPhoto != null) ...[
                  const Divider(color: AppColors.border),
                  ListTile(
                    leading: const Icon(Icons.delete, color: AppColors.danger),
                    title: const Text(
                      'Supprimer la photo',
                      style: TextStyle(color: AppColors.danger, fontFamily: 'Inter'),
                    ),
                    onTap: () {
                      widget.onPhotoSelected(null);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () => _showPicker(context),
        child: Stack(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface2,
                border: Border.all(color: AppColors.border),
                image: widget.selectedPhoto != null
                    ? DecorationImage(
                        image: FileImage(widget.selectedPhoto!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: widget.selectedPhoto == null
                  ? const Icon(
                      Icons.camera_alt,
                      size: 32,
                      color: AppColors.inkMuted,
                    )
                  : null,
            ),
            // Edit badge
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.edit,
                  size: 14,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
