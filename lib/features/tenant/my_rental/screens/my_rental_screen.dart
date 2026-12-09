import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/rental_providers.dart';

/// Tenant Rental tab: house, room, rent terms and house info.
class MyRentalScreen extends ConsumerWidget {
  const MyRentalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenancy = ref.watch(activeTenancyProvider).valueOrNull;
    final house = ref.watch(myRentalHouseProvider).valueOrNull;

    if (tenancy == null) {
      return const EmptyState(
        title: 'No active rental',
        icon: Icons.home_outlined,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Text(
          'My rental',
          style: AppTextStyles.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 16),
        HouseImageCard(
          title: tenancy.houseName,
          address: house?.address ?? '',
          imageUrls: house?.photoUrls ?? const [],
          details: tenancy.roomLabel,
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            children: [
              _Row('Room', tenancy.roomLabel),
              _Row('Monthly rent', tenancy.monthlyRate.peso),
              _Row('Monthly due day', 'Day ${tenancy.dueDay}'),
              if (tenancy.moveInDate != null)
                _Row(
                  'First rent due',
                  tenancy.dueDateFor(tenancy.moveInDate!).shortDate,
                ),
              _Row('Deposit', tenancy.depositAmount.peso),
              _Row('Move-in', tenancy.moveInDate?.shortDate ?? '-'),
            ],
          ),
        ),
        if (house != null) ...[
          const SizedBox(height: 24),
          const SectionHeader(title: 'About your house'),
          HouseInfoSection(house: house),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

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
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
