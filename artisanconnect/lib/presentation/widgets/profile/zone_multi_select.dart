import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';

/// Zone data for the multi-select.
class Zone {
  final String id;
  final String name;

  const Zone({required this.id, required this.name});
}

/// All 20 Dakar communes from migrations/002_seed_data.sql.
const List<Zone> allZones = [
  Zone(id: 'plateau', name: 'Plateau'),
  Zone(id: 'medina', name: 'Médina'),
  Zone(id: 'fann', name: 'Fann'),
  Zone(id: 'point_e', name: 'Point E'),
  Zone(id: 'almadies', name: 'Almadies'),
  Zone(id: 'ngor', name: 'Ngor'),
  Zone(id: 'ouakam', name: 'Ouakam'),
  Zone(id: 'sacre_coeur', name: 'Sacré-Cœur'),
  Zone(id: 'grand_dakar', name: 'Grand Dakar'),
  Zone(id: 'grand_yoff', name: 'Grand Yoff'),
  Zone(id: 'hlm', name: 'HLM'),
  Zone(id: 'parcelles_assainies', name: 'Parcelles Assainies'),
  Zone(id: 'guediawaye', name: 'Guédiawaye'),
  Zone(id: 'patte_doie', name: "Patte d'Oie"),
  Zone(id: 'colobane', name: 'Colobane'),
  Zone(id: 'yoff', name: 'Yoff'),
  Zone(id: 'maristes', name: 'Maristes'),
  Zone(id: 'gueule_tapee', name: 'Gueule Tapée'),
  Zone(id: 'fass', name: 'Fass'),
  Zone(id: 'mermoz', name: 'Mermoz'),
];

/// Multi-select widget for zones.
///
/// Shows selected zones as chips with remove button.
/// Tapping opens bottom sheet with checkbox list.
/// Max 3 zones allowed.
class ZoneMultiSelect extends StatelessWidget {
  final List<String> selectedZoneIds;
  final ValueChanged<List<String>> onChanged;
  final List<Zone> availableZones;

  const ZoneMultiSelect({
    super.key,
    required this.selectedZoneIds,
    required this.onChanged,
    this.availableZones = allZones,
  });

  void _openZoneSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) {
        return _ZoneSelectorSheet(
          selectedZoneIds: selectedZoneIds,
          availableZones: availableZones,
          onConfirm: onChanged,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.zonesLabel,
          style: AppTextStyles.bodyStrong,
        ),
        const SizedBox(height: AppSpacing.xs),
        // Selected zones as chips
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: selectedZoneIds.map((zoneId) {
            final zone = availableZones.firstWhere(
              (z) => z.id == zoneId,
              orElse: () => Zone(id: zoneId, name: zoneId),
            );
            return Chip(
              label: Text(
                zone.name,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontFamily: 'Inter',
                  fontSize: 13,
                ),
              ),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                onChanged(
                  selectedZoneIds.where((id) => id != zoneId).toList(),
                );
              },
              backgroundColor: AppColors.primary20,
              side: const BorderSide(color: AppColors.primary),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.xs),
        // "Select zones" button
        InkWell(
          onTap: () => _openZoneSelector(context),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.selectZones,
                  style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
                ),
                const Icon(Icons.arrow_drop_down, color: AppColors.inkMuted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bottom sheet for zone selection.
class _ZoneSelectorSheet extends StatefulWidget {
  final List<String> selectedZoneIds;
  final List<Zone> availableZones;
  final ValueChanged<List<String>> onConfirm;

  const _ZoneSelectorSheet({
    required this.selectedZoneIds,
    required this.availableZones,
    required this.onConfirm,
  });

  @override
  State<_ZoneSelectorSheet> createState() => _ZoneSelectorSheetState();
}

class _ZoneSelectorSheetState extends State<_ZoneSelectorSheet> {
  late List<String> _tempSelected;

  @override
  void initState() {
    super.initState();
    _tempSelected = List.from(widget.selectedZoneIds);
  }

  void _toggleZone(String zoneId) {
    if (_tempSelected.contains(zoneId)) {
      setState(() {
        _tempSelected.remove(zoneId);
      });
    } else {
      if (_tempSelected.length >= 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.zonesMaxHint),
            duration: const Duration(seconds: 2),
            backgroundColor: AppColors.surface1,
          ),
        );
        return;
      }
      setState(() {
        _tempSelected.add(zoneId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.zonesLabel,
                style: AppTextStyles.headline,
              ),
              TextButton(
                onPressed: () {
                  widget.onConfirm(_tempSelected);
                  Navigator.pop(context);
                },
                child: const Text(
                  'OK',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const Divider(color: AppColors.border),
          const SizedBox(height: AppSpacing.xs),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.availableZones.length,
              itemBuilder: (context, index) {
                final zone = widget.availableZones[index];
                final isSelected = _tempSelected.contains(zone.id);
                return CheckboxListTile(
                  title: Text(
                    zone.name,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontFamily: 'Inter',
                    ),
                  ),
                  value: isSelected,
                  onChanged: (_) => _toggleZone(zone.id),
                  activeColor: AppColors.primary,
                  checkColor: AppColors.onPrimary,
                  contentPadding: EdgeInsets.zero,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
