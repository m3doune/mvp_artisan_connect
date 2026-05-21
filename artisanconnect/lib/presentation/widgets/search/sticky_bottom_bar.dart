import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../widgets/primary_button.dart';

/// Sticky bottom bar for the artisan detail screen.
///
/// Contains a single "Réserver" button. The "Contacter" button is
/// hidden entirely per D-11 (gated for Phase 5).
class StickyBottomBar extends StatelessWidget {
  final VoidCallback onReserve;

  const StickyBottomBar({
    super.key,
    required this.onReserve,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surface1,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: PrimaryButton(
        text: 'Réserver',
        onPressed: onReserve,
        variant: ButtonVariant.primary,
      ),
    );
  }
}
