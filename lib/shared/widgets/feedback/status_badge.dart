import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/app/theme/theme.dart';

enum BadgeTone { success, warning, danger, neutral }

/// Small colored status pill. Use the named constructors for model statuses.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.tone = BadgeTone.neutral});

  final String label;
  final BadgeTone tone;

  factory StatusBadge.room(RoomStatus s) => StatusBadge(s.label,
      tone: switch (s) {
        RoomStatus.vacant => BadgeTone.neutral,
        RoomStatus.occupied => BadgeTone.success,
        RoomStatus.underRepair => BadgeTone.warning,
      });

  factory StatusBadge.application(ApplicationStatus s) => StatusBadge(s.label,
      tone: switch (s) {
        ApplicationStatus.applied => BadgeTone.warning,
        ApplicationStatus.approved => BadgeTone.success,
        ApplicationStatus.rejected => BadgeTone.danger,
        ApplicationStatus.closed => BadgeTone.neutral,
      });

  factory StatusBadge.payment(PaymentStatus s) => StatusBadge(s.label,
      tone: switch (s) {
        PaymentStatus.paid => BadgeTone.success,
        PaymentStatus.partial => BadgeTone.warning,
        PaymentStatus.unpaid => BadgeTone.neutral,
        PaymentStatus.overdue => BadgeTone.danger,
      });

  factory StatusBadge.request(RequestStatus s) => StatusBadge(s.label,
      tone: switch (s) {
        RequestStatus.open => BadgeTone.warning,
        RequestStatus.inProgress => BadgeTone.neutral,
        RequestStatus.done => BadgeTone.success,
      });

  factory StatusBadge.subscription(SubscriptionStatus s) => StatusBadge(s.label,
      tone: switch (s) {
        SubscriptionStatus.none => BadgeTone.neutral,
        SubscriptionStatus.pending => BadgeTone.warning,
        SubscriptionStatus.active => BadgeTone.success,
        SubscriptionStatus.expired => BadgeTone.danger,
      });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      BadgeTone.success => (AppColors.successBg, AppColors.success),
      BadgeTone.warning => (AppColors.warningBg, AppColors.warning),
      BadgeTone.danger => (AppColors.dangerBg, AppColors.danger),
      BadgeTone.neutral => (AppColors.neutralBg, AppColors.neutral),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppSpacing.radiusPill)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
