import 'package:flutter/material.dart';

import '../../common/empty_state.dart';

/// Placeholder — Plan 04 will implement artisan detail with full profile.
class ArtisanDetailScreen extends StatelessWidget {
  final String artisanId;

  const ArtisanDetailScreen({
    super.key,
    required this.artisanId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artisan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: const EmptyState(
        icon: Icons.person_outline,
        title: 'Profil artisan',
        subtitle: 'Les détails de l\'artisan apparaîtront ici.',
      ),
    );
  }
}
