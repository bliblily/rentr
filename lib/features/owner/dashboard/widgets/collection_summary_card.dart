import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';
import '../providers/dashboard_providers.dart';
import '../../shell/owner_tab_provider.dart';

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
                leadingIcon: Icons.calendar_month_outlined,
                progressColor: AppColors.accent,
                footer: 'of ${s.expected.peso} expected · '
                    '${s.occupiedRooms} of ${s.totalRooms} rooms occupied',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DashboardMetricCard(
                      value: '${s.overdue}',
                      label: 'Overdue tenants',
                      icon: Icons.event_busy_outlined,
                      onTap: () =>
                          ref.read(ownerTabIndexProvider.notifier).state = 2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DashboardMetricCard(
                      value: '${s.openRequests}',
                      label: 'Open requests',
                      icon: Icons.chat_bubble_outline_rounded,
                      onTap: () => context.push(RouteNames.ownerMaintenance),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
  }
}

class _DashboardMetricCard extends StatelessWidget {
  const _DashboardMetricCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String value;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: AppColors.dangerBg,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.accent, size: 23),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: AppTextStyles.statNumber.copyWith(fontSize: 26),
              ),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.mute,
          size: 23,
        ),
      ],
    ),
  );
}
