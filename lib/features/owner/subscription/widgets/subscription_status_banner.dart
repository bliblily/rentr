import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';
import 'package:rentr/app/theme/theme.dart';

/// Pending or expired notice above the plans. Nothing for active or never-subscribed owners.
class SubscriptionStatusBanner extends StatelessWidget {
  const SubscriptionStatusBanner({super.key, required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final (text, bg, fg) = switch (subscription.status) {
      SubscriptionStatus.pending => (
          'Payment submitted. We are reviewing it, and your plan will activate once it is approved.',
          AppColors.warningBg,
          AppColors.warning,
        ),
      SubscriptionStatus.expired => (
          'Your plan has expired. Choose a plan to continue managing your houses.',
          AppColors.dangerBg,
          AppColors.danger,
        ),
      _ => ('', Colors.transparent, Colors.transparent),
    };
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        color: bg,
        borderColor: bg,
        child: Text(text, style: TextStyle(color: fg, fontSize: 13)),
      ),
    );
  }
}
