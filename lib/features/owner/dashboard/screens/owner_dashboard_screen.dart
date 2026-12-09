import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';
import '../../boarding_houses/widgets/house_menu.dart';
import '../../boarding_houses/widgets/house_switcher.dart';
import '../widgets/collection_summary_card.dart';
import '../widgets/my_houses_section.dart';

class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appUserProvider).valueOrNull;
    final houses = ref.watch(ownerHousesProvider);
    final selected = ref.watch(selectedHouseProvider);
    final firstName = user == null ? '' : user.name.split(' ').first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Text('Hi, $firstName', style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
        const SizedBox(height: 3),
        Text(
          'Here’s what’s happening with your boarding houses today.',
          style: AppTextStyles.caption.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 14),
        if (selected != null) ...[
          const HouseSwitcher(),
          const SizedBox(height: 16),
          CollectionSummaryCard(houseId: selected.id),
          const SizedBox(height: 24),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                'My Boarding Houses',
                style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
              ),
            ),
            TextButton.icon(
              onPressed: () => openAddHouse(context, ref),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Add'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          ],
        ),
        _PlanNote(houseCount: houses.valueOrNull?.length ?? 0),
        const SizedBox(height: 12),
        houses.when(
          loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
          error: (e, _) => ErrorView(error: e),
          data: (list) => MyHousesSection(houses: list),
        ),
      ],
    );
  }
}

class _PlanNote extends ConsumerWidget {
  const _PlanNote({required this.houseCount});

  final int houseCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(subscriptionProvider).valueOrNull?.plan;
    if (plan == null) return const SizedBox.shrink();
    final limit = plan.isUnlimited ? 'unlimited' : '${plan.maxHouses}';
    return AppCard(
      color: AppColors.neutralBg,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Text(
        'Plan: ${plan.name} · $houseCount of $limit houses',
        style: AppTextStyles.caption.copyWith(color: AppColors.neutral),
      ),
    );
  }
}
