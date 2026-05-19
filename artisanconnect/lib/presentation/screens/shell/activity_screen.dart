import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../common/empty_state.dart';

/// Activity/bookings tab screen — empty state placeholder.
/// Phase 4 will add booking list.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.navActivity)),
      body: const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Aucune activité',
        subtitle: 'Vos réservations et demandes apparaîtront ici',
        actionLabel: null,
        onAction: null,
      ),
    );
  }
}
