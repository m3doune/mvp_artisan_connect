import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/kyc_document.dart';

/// Color-coded status badge widget for KYC states.
///
/// Renders a circular icon with semantic colors:
/// - pending: orange clock (#F5A623)
/// - approved: green checkmark (#00C805)
/// - rejected: red X (#FF5000)
class StatusBadge extends StatelessWidget {
  final KycStatus status;
  final double size;

  const StatusBadge({
    super.key,
    required this.status,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    final color = _statusColor;
    final icon = _statusIcon;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: color,
        size: size * 0.6,
      ),
    );
  }

  Color get _statusColor {
    switch (status) {
      case KycStatus.pending:
        return AppColors.warning;
      case KycStatus.approved:
        return AppColors.primary;
      case KycStatus.rejected:
        return AppColors.danger;
    }
  }

  IconData get _statusIcon {
    switch (status) {
      case KycStatus.pending:
        return Icons.schedule;
      case KycStatus.approved:
        return Icons.check_circle;
      case KycStatus.rejected:
        return Icons.cancel;
    }
  }
}
