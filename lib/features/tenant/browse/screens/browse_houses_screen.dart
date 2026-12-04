import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/browse_providers.dart';

/// Guest home: search and browse published boarding houses.
class BrowseHousesScreen extends ConsumerWidget {
  const BrowseHousesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(browseItemsProvider);
    final searching = ref.watch(browseQueryProvider).trim().isNotEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        SearchPillField(
          onChanged: (value) =>
              ref.read(browseQueryProvider.notifier).state = value,
        ),
        const SizedBox(height: 20),
        Text('Houses Near You', style: AppTextStyles.screenTitle),
        const SizedBox(height: 8),
        const AppCard(
          color: AppColors.neutralBg,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            AppStrings.lockedFeaturesNotice,
            style: TextStyle(fontSize: 12.5, color: AppColors.neutral),
          ),
        ),
        const SizedBox(height: 16),
        items.when(
          loading: () =>
              const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () {
              ref.invalidate(publishedHousesProvider);
              ref.invalidate(allVacantRoomsProvider);
            },
          ),
          data: (list) => list.isEmpty
              ? EmptyState(
                  title: searching ? 'No matches' : 'No boarding houses yet',
                  message: searching
                      ? 'Try a different name or area.'
                      : 'Check back soon.',
                  icon: Icons.search_off_rounded,
                )
              : Column(
                  children: [
                    for (final item in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: HouseImageCard(
                          title: item.house.name,
                          address: item.house.address,
                          imageUrls: item.house.photoUrls,
                          details: item.vacantCount == 0
                              ? 'No vacancies'
                              : '${Formatters.count(item.vacantCount, 'room')} vacant · '
                                    'from ${item.fromRate!.peso}',
                          showBookmark: true,
                          onTap: () => context.push(
                            RouteNames.guestHouse(item.house.id),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
