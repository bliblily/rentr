import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

/// Read-only amenity pills (ink background, white text).
class AmenityPills extends StatelessWidget {
  const AmenityPills(this.amenities, {super.key});

  final List<String> amenities;

  @override
  Widget build(BuildContext context) {
    if (amenities.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final a in amenities)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Text(a, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
      ],
    );
  }
}