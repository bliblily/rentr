import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/app/theme/theme.dart';

import '../cards/app_card.dart';

/// Description, amenities, contact, curfew and rules of a boarding house.
/// Shown on the owner detail page and the tenant house page.
class HouseInfoSection extends StatelessWidget {
  const HouseInfoSection({super.key, required this.house});

  final BoardingHouse house;

  @override
  Widget build(BuildContext context) {
    final sections = <Widget>[
      if (house.description.isNotEmpty)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('About', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(house.description),
            ],
          ),
        ),
      if (house.amenities.isNotEmpty)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final a in house.amenities) _AmenityPill(a)],
        ),
      if (house.contactNumber.isNotEmpty || house.curfew.isNotEmpty)
        AppCard(
          child: Column(
            children: [
              if (house.contactNumber.isNotEmpty)
                _DetailRow('Contact', Formatters.phone(house.contactNumber)),
              if (house.curfew.isNotEmpty) _DetailRow('Curfew', house.curfew),
            ],
          ),
        ),
      if (house.ruleLines.isNotEmpty)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('House rules', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              for (final rule in house.ruleLines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text('• $rule', style: AppTextStyles.caption.copyWith(fontSize: 13)),
                ),
            ],
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          sections[i],
        ],
      ],
    );
  }
}

class _AmenityPill extends StatelessWidget {
  const _AmenityPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.caption),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
