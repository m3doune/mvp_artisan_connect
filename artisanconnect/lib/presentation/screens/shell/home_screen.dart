import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../common/empty_state.dart';

/// Home tab screen — empty state placeholder.
/// Phase 3 will add category grid and search.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.navHome)),
      body: const EmptyState(
        icon: Icons.home_outlined,
        title: 'Bienvenue sur ArtisanConnect',
        subtitle:
            'Trouvez un artisan vérifié pour vos travaux à Dakar',
        actionLabel: null,
        onAction: null,
      ),
    );
  }
}
