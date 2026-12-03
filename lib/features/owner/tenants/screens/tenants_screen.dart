import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../boarding_houses/widgets/house_menu.dart';
import '../../boarding_houses/widgets/house_switcher.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../providers/tenant_providers.dart';
import 'applications_screen.dart';

enum _Segment { applications, tenants }

/// Owner Tenants tab: pending applications and current tenants of the selected house.
class OwnerTenantsScreen extends ConsumerStatefulWidget {
  const OwnerTenantsScreen({super.key});

  @override
  ConsumerState<OwnerTenantsScreen> createState() => _OwnerTenantsScreenState();
}

class _OwnerTenantsScreenState extends ConsumerState<OwnerTenantsScreen> {
  _Segment _segment = _Segment.applications;

  @override
  Widget build(BuildContext context) {
    final house = ref.watch(selectedHouseProvider);
    if (house == null) {
      return EmptyState(
        title: 'No boarding house yet',
        message: 'Add a boarding house and rooms before you manage tenants.',
        icon: Icons.people_outline_rounded,
        actionLabel: 'Add boarding house',
        onAction: () => openAddHouse(context, ref),
      );
    }

    final pendingCount = ref.watch(pendingApplicationsProvider(house.id)).valueOrNull?.length ?? 0;
    final tenancies = ref.watch(houseTenanciesProvider(house.id));
    final tenantCount = tenancies.valueOrNull?.length ?? 0;

    return Scaffold(
      floatingActionButton: _segment == _Segment.tenants
          ? FloatingActionButton.extended(
              onPressed: () => context.push(RouteNames.ownerTenantAdd(house.id)),
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Add tenant'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 96),
        children: [
          Text('Tenants', style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
          const SizedBox(height: 12),
          const HouseSwitcher(),
          const SizedBox(height: 16),
          SegmentedToggle<_Segment>(
            options: _Segment.values,
            selected: _segment,
            labelOf: (s) => s == _Segment.applications
                ? (pendingCount > 0 ? 'Applications ($pendingCount)' : 'Applications')
                : 'Tenants ($tenantCount)',
            onChanged: (s) => setState(() => _segment = s),
          ),
          const SizedBox(height: 16),
          if (_segment == _Segment.applications)
            OwnerApplicationsView(houseId: house.id)
          else
            _TenantsList(tenancies: tenancies),
        ],
      ),
    );
  }
}

class _TenantsList extends StatelessWidget {
  const _TenantsList({required this.tenancies});

  final AsyncValue<List<Tenancy>> tenancies;

  @override
  Widget build(BuildContext context) {
    return tenancies.when(
      loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
      error: (e, _) => ErrorView(error: e),
      data: (list) => list.isEmpty
          ? const EmptyState(
              title: 'No tenants yet',
              message: 'Approve an application, or tap Add tenant for someone already staying.',
              icon: Icons.people_outline_rounded,
            )
          : Column(
              children: [
                for (final t in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InfoListTile(
                      title: t.tenantName,
                      subtitle:
                          '${t.roomLabel} · ${t.monthlyRate.peso}/mo · due day ${t.dueDay}',
                      leading: UserAvatar(name: t.tenantName, radius: 22),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(RouteNames.ownerTenant(t.id)),
                    ),
                  ),
              ],
            ),
    );
  }
}