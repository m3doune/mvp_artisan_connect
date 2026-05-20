import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';

/// Payment method option.
class PaymentMethod {
  final String value;
  final String label;

  const PaymentMethod({required this.value, required this.label});
}

/// All available payment methods.
const List<PaymentMethod> paymentMethods = [
  PaymentMethod(value: 'cash', label: AppStrings.paymentCash),
  PaymentMethod(value: 'wave', label: AppStrings.paymentWave),
  PaymentMethod(value: 'orange_money', label: AppStrings.paymentOrangeMoney),
];

/// Checkbox list for payment methods.
///
/// At least one required — shows error if none selected on submit.
class PaymentMethodCheckboxes extends StatelessWidget {
  final List<String> selectedMethods;
  final ValueChanged<List<String>> onChanged;
  final String? errorText;

  const PaymentMethodCheckboxes({
    super.key,
    required this.selectedMethods,
    required this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.paymentMethodsLabel,
          style: AppTextStyles.bodyStrong,
        ),
        const SizedBox(height: AppSpacing.xs),
        ...paymentMethods.map((method) {
          final isSelected = selectedMethods.contains(method.value);
          return CheckboxListTile(
            title: Text(
              method.label,
              style: const TextStyle(
                color: AppColors.ink,
                fontFamily: 'Inter',
              ),
            ),
            value: isSelected,
            onChanged: (selected) {
              if (selected == true) {
                onChanged([...selectedMethods, method.value]);
              } else {
                onChanged(
                  selectedMethods
                      .where((v) => v != method.value)
                      .toList(),
                );
              }
            },
            activeColor: AppColors.primary,
            checkColor: AppColors.onPrimary,
            contentPadding: EdgeInsets.zero,
          );
        }),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            errorText!,
            style: const TextStyle(
              color: AppColors.danger,
              fontFamily: 'Inter',
              fontSize: 13,
            ),
          ),
        ],
      ],
    );
  }
}
