import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';
import 'app_card.dart';

/// Big number with a label (Overdue tenants, Open requests).
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.value, required this.label, this.valueColor, this.onTap});

  final String value;
  final String label;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTextStyles.statNumber.copyWith(color: valueColor)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
