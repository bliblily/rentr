import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';
import '../providers/dashboard_providers.dart';

/// Collected vs expected rent, plus overdue tenants and open requests.
class CollectionSummaryCard extends ConsumerWidget {
  const CollectionSummaryCard({super.key, required this.houseId});

  final String houseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(dashboardStatsProvider(houseId)).when(
          loading: () => Container(
            height: 190,
            decoration: BoxDecoration(
              color: AppColors.neutralBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
          ),
          error: (e, _) => ErrorView(error: e),
          data: (s) => Column(
            children: [
              HeroSummaryCard(
                title: 'Collected this month',
                value: s.collected.peso,
                progress: s.progress,
                footer: 'of ${s.expected.peso} expected · '
                    '${s.occupiedRooms} of ${s.totalRooms} rooms occupied',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '${s.overdue}',
                      label: 'Overdue tenants',
                      valueColor: s.overdue > 0 ? AppColors.danger : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: StatCard(value: '${s.openRequests}', label: 'Open requests')),
                ],
              ),
            ],
          ),
        );
  }
}
