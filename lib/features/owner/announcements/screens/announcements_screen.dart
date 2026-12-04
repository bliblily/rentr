import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../boarding_houses/widgets/house_switcher.dart';
import '../providers/announcement_providers.dart';
import '../widgets/announcement_tile.dart';

/// Announcements posted to the selected house.
class OwnerAnnouncementsScreen extends ConsumerWidget {
  const OwnerAnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final house = ref.watch(selectedHouseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      floatingActionButton: house == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(RouteNames.ownerAnnouncementNew),
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Post'),
            ),
      body: house == null
          ? const EmptyState(title: 'No boarding house yet', icon: Icons.campaign_outlined)
          : ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 96),
              children: [
                const HouseSwitcher(),
                const SizedBox(height: 16),
                ref.watch(houseAnnouncementsProvider(house.id)).when(
                      loading: () =>
                          const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
                      error: (e, _) => ErrorView(error: e),
                      data: (list) => list.isEmpty
                          ? const EmptyState(
                              title: 'No announcements yet',
                              message: 'Tap Post to tell your tenants something.',
                              icon: Icons.campaign_outlined,
                            )
                          : Column(
                              children: [
                                for (final a in list)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: OwnerAnnouncementTile(announcement: a),
                                  ),
                              ],
                            ),
                    ),
              ],
            ),
    );
  }
}
