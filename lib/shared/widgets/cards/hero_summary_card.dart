import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

/// Dark summary card with a progress bar (collected vs expected rent, balance due).
class HeroSummaryCard extends StatelessWidget {
  const HeroSummaryCard({
    super.key,
    required this.title,
    required this.value,
    this.progress,
    this.footer,
  });

  final String title;
  final String value;

  /// 0 to 1. Hidden when null.
  final double? progress;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    const soft = TextStyle(color: Color(0xB8FFFFFF), fontSize: 12.5);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: soft),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.statNumber.copyWith(color: Colors.white, fontSize: 34),
          ),
          if (progress != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              child: LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: const Color(0x33FFFFFF),
                color: Colors.white,
              ),
            ),
          ],
          if (footer != null) ...[const SizedBox(height: 10), Text(footer!, style: soft)],
        ],
      ),
    );
  }
}
