import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../common/empty_state.dart';

/// Placeholder — Plan 03 will implement search results with filters.
class SearchResultsScreen extends StatelessWidget {
  final String? query;
  final String? categorySlug;
  final String? zoneName;

  const SearchResultsScreen({
    super.key,
    this.query,
    this.categorySlug,
    this.zoneName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          categorySlug != null
              ? categorySlug!
              : zoneName != null
                  ? 'Résultats • $zoneName'
                  : 'Recherche',
          style: AppTextStyles.title,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: const EmptyState(
        icon: Icons.search,
        title: 'Résultats de recherche',
        subtitle: 'Les résultats apparaîtront ici.',
      ),
    );
  }
}
