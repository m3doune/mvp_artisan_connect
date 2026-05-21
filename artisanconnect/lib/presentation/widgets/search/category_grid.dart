import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/category_emojis.dart';
import '../../../core/constants/seed_data.dart';
import 'category_grid_item.dart';

/// 3x4 grid of category items sorted by sortOrder.
///
/// Renders all 13 categories from seed_data.dart.
/// Each item shows an emoji icon + label.
class CategoryGrid extends StatelessWidget {
  final ValueChanged<String>? onCategoryTap;

  const CategoryGrid({
    super.key,
    this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    // Sort categories by sortOrder
    final sortedCategories = List<Map<String, dynamic>>.from(SeedData.categories)
      ..sort((a, b) => (a['sortOrder'] as int).compareTo(b['sortOrder'] as int));

    return GridView.count(
      crossAxisCount: 3,
      childAspectRatio: 0.85,
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.xs,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: sortedCategories.map((cat) {
        final slug = cat['slug'] as String;
        final name = cat['name'] as String;
        final emoji = CategoryEmojis.getEmoji(slug);

        return CategoryGridItem(
          emoji: emoji,
          label: name,
          onTap: onCategoryTap != null
              ? () => onCategoryTap!(slug)
              : null,
        );
      }).toList(),
    );
  }
}
