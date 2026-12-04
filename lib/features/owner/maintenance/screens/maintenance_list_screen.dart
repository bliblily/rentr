import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../boarding_houses/widgets/house_switcher.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../providers/maintenance_providers.dart';
import '../widgets/maintenance_tile.dart';

/// Maintenance requests of the selected house: open or done.
class OwnerMaintenanceListScreen extends ConsumerWidget {
  const OwnerMaintenanceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final house = ref.watch(selectedHouseProvider);
    final filter = ref.watch(requestFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Maintenance')),
      body: house == null
          ? const EmptyState(
              title: 'No boarding house yet',
              icon: Icons.build_outlined,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
              children: [
                const HouseSwitcher(),
                const SizedBox(height: 12),
                SegmentedToggle<RequestFilter>(
                  options: RequestFilter.values,
                  selected: filter,
                  labelOf: (f) => f == RequestFilter.open ? 'Open' : 'Done',
                  onChanged: (f) => ref.read(requestFilterProvider.notifier).state = f,
                ),
                const SizedBox(height: 16),
                ref.watch(houseRequestsProvider(house.id)).when(
                      loading: () =>
                          const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
                      error: (e, _) => ErrorView(error: e),
                      data: (all) {
                        final shown = all
                            .where((r) => filter == RequestFilter.open ? r.isOpen : !r.isOpen)
                            .toList();
                        if (shown.isEmpty) {
                          return EmptyState(
                            title: filter == RequestFilter.open
                                ? 'No open requests'
                                : 'No finished requests',
                            message: 'Requests from your tenants show up here.',
                            icon: Icons.build_outlined,
                          );
                        }
                        return Column(
                          children: [
                            for (final r in shown)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: MaintenanceTile(
                                  request: r,
                                  onTap: () =>
                                      context.push(RouteNames.ownerMaintenanceDetail(r.id)),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
              ],
            ),
    );
  }
}
