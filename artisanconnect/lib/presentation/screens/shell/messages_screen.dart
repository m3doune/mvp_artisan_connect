import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../common/empty_state.dart';

/// Messages tab screen — empty state placeholder.
/// Phase 5 will add chat list.
/// Note: subtitle explains that chat is gated behind bookings (PRD.md section 5.4).
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.navMessages)),
      body: const EmptyState(
        icon: Icons.chat_bubble_outline,
        title: 'Aucun message',
        subtitle: 'Vos conversations apparaîtront après une réservation',
        actionLabel: null,
        onAction: null,
      ),
    );
  }
}
