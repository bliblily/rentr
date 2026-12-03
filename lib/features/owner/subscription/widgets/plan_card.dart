import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';
import 'package:rentr/app/theme/theme.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.onChoose, this.enabled = true});

  final SubscriptionPlan plan;
  final VoidCallback onChoose;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(plan.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              Text('${plan.pricePerMonth.peso}/mo', style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 2),
          Text('${plan.houseLimitLabel} · unlimited rooms and tenants', style: AppTextStyles.caption),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Choose ${plan.name}',
            onPressed: enabled ? onChoose : null,
          ),
        ],
      ),
    );
  }
}
