import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/seed_data.dart';
import '../../../core/theme/app_theme.dart';
import '../../common/haptic_mixin.dart';

/// Zone selector widget for the Home screen.
///
/// Displays the current zone name with a location icon.
/// Tappable → shows a dropdown menu of 20 Dakar commune names.
class ZoneSelector extends StatelessWidget {
  final String? zoneName;
  final ValueChanged<String>? onChanged;

  const ZoneSelector({
    super.key,
    this.zoneName,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = (zoneName != null && zoneName!.isNotEmpty)
        ? zoneName!
        : AppStrings.selectMyZone;
    final isFallback = zoneName == null || zoneName!.isEmpty;
    final textColor = isFallback ? AppColors.inkMuted : AppColors.ink;

    return InkWell(
      onTap: onChanged != null ? () => _showZoneMenu(context) : null,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on,
              size: 20,
              color: AppColors.inkMuted,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              displayName,
              style: AppTextStyles.title.copyWith(color: textColor),
            ),
            if (onChanged != null) ...[
              const SizedBox(width: AppSpacing.xxs),
              const Icon(
                Icons.arrow_drop_down,
                size: 20,
                color: AppColors.inkMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showZoneMenu(BuildContext context) {
    HapticFeedbackHelper.conditional(
      () => HapticFeedbackHelper.send(),
      context,
    );

    final zoneNames = SeedData.zones
        .map((z) => z['name'] as String)
        .toList();

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(0, 100, 0, 0),
      items: zoneNames.map((name) {
        return PopupMenuItem<String>(
          value: name,
          child: Text(name),
        );
      }).toList(),
    ).then((selected) {
      if (selected != null && onChanged != null) {
        onChanged!(selected);
      }
    });
  }
}
