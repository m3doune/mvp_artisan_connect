import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';

/// Category data for the chip selector.
class Category {
  final String id;
  final String name;

  const Category({required this.id, required this.name});
}

/// All 13 seeded categories from migrations/002_seed_data.sql.
const List<Category> allCategories = [
  Category(id: 'plombier', name: 'Plombier'),
  Category(id: 'electricien', name: 'Électricien'),
  Category(id: 'macon', name: 'Maçon'),
  Category(id: 'menuisier', name: 'Menuisier'),
  Category(id: 'peintre', name: 'Peintre'),
  Category(id: 'serrurier', name: 'Serrurier'),
  Category(id: 'climaticien', name: 'Climaticien'),
  Category(id: 'jardinier', name: 'Jardinier'),
  Category(id: 'mecanicien', name: 'Mécanicien'),
  Category(id: 'technicien_electromenager', name: 'Technicien électroménager'),
  Category(id: 'tapissier', name: 'Tapissier'),
  Category(id: 'vitrier', name: 'Vitrier'),
  Category(id: 'etancheur', name: 'Étancheur'),
];

/// Chip multi-select widget for categories.
///
/// Tapping toggles selection. Max 3 categories allowed.
class CategoryChipSelector extends StatelessWidget {
  final List<String> selectedCategoryIds;
  final ValueChanged<List<String>> onChanged;
  final List<Category> availableCategories;

  const CategoryChipSelector({
    super.key,
    required this.selectedCategoryIds,
    required this.onChanged,
    this.availableCategories = allCategories,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.categoriesLabel,
          style: AppTextStyles.bodyStrong,
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: availableCategories.map((category) {
            final isSelected = selectedCategoryIds.contains(category.id);
            return FilterChip(
              label: Text(category.name),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  if (selectedCategoryIds.length >= 3) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(AppStrings.categoriesMaxHint),
                        duration: const Duration(seconds: 2),
                        backgroundColor: AppColors.surface1,
                      ),
                    );
                    return;
                  }
                  onChanged([...selectedCategoryIds, category.id]);
                } else {
                  onChanged(
                    selectedCategoryIds
                        .where((id) => id != category.id)
                        .toList(),
                  );
                }
              },
              selectedColor: AppColors.primary20,
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.ink,
                fontFamily: 'Inter',
                fontSize: 13,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
