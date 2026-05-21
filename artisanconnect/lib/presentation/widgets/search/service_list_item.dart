import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

/// A single row in the services list on the artisan detail screen.
///
/// Shows service name on the left and FCFA price on the right,
/// with a Divider below the row.
class ServiceListItem extends StatelessWidget {
  final String serviceName;
  final int priceFCFA;

  const ServiceListItem({
    super.key,
    required this.serviceName,
    required this.priceFCFA,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  serviceName,
                  style: AppTextStyles.body,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                formatFCFA(priceFCFA),
                style: AppTextStyles.bodyStrong,
              ),
            ],
          ),
        ),
        const Divider(
          color: AppColors.border,
          thickness: 1,
          height: 0,
        ),
      ],
    );
  }
}
