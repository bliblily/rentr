import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../boarding_houses/widgets/house_menu.dart';
import '../../boarding_houses/widgets/house_switcher.dart';
import '../../tenants/providers/tenants_controller.dart';
import '../../tenants/widgets/tenancy_terms_sheet.dart';
import '../providers/rental_providers.dart';
import '../widgets/rent_status_tile.dart';

/// Owner Rent tab: who paid, who is overdue, for the selected house and month.
class OwnerRentalMonitoringScreen extends ConsumerWidget {
  const OwnerRentalMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final house = ref.watch(selectedHouseProvider);
    if (house == null) {
      return EmptyState(
        title: 'No boarding house yet',
        message: 'Add a boarding house and tenants to track rent.',
        icon: Icons.payments_outlined,
        actionLabel: 'Add boarding house',
        onAction: () => openAddHouse(context, ref),
      );
    }

    final month = ref.watch(rentMonthProvider);
    final summary = ref.watch(rentSummaryProvider(house.id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Rent', style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
            ),
            TextLinkButton(
              label: 'History',
              onPressed: () => context.push(RouteNames.ownerPaymentHistory(house.id)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const HouseSwitcher(),
        const SizedBox(height: 12),
        _MonthSwitcher(month: month),
        const SizedBox(height: 12),
        summary.when(
          loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
          error: (e, _) => ErrorView(error: e),
          data: (s) => Column(
            children: [
              HeroSummaryCard(
                title: 'Collected in ${month.monthLabel}',
                value: s.collected.peso,
                progress: s.progress,
                footer: 'of ${s.expected.peso} expected · '
                    '${s.paidCount} of ${s.rows.length} paid',
              ),
              const SizedBox(height: 16),
              if (s.rows.isEmpty)
                const EmptyState(
                  title: 'No tenants this month',
                  message: 'Confirmed tenants will show up here.',
                  icon: Icons.people_outline_rounded,
                )
              else
                for (final row in s.rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: RentStatusTile(
                      row: row,
                      onUpdateDues: () => context.push(
                        RouteNames.ownerUpdateDues(
                          row.tenancy.id,
                          month.monthKey,
                        ),
                      ),
                      onRecordPayment: () => context.push(
                        RouteNames.ownerRecordPayment(
                          row.tenancy.id,
                          month.monthKey,
                        ),
                      ),
                      onEditRent: () => _editTerms(context, ref, row),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editTerms(
    BuildContext context,
    WidgetRef ref,
    RentRow row,
  ) async {
    final tenancy = row.tenancy;
    final terms = await TenancyTermsSheet.show(
      context,
      title: 'Edit tenancy terms',
      confirmLabel: 'Save changes',
      defaultRate: tenancy.monthlyRate,
      defaultDueDay: tenancy.dueDay,
      defaultDeposit: tenancy.depositAmount,
      askMoveInDate: false,
    );
    if (terms == null || !context.mounted) return;
    final controller = ref.read(tenantsControllerProvider.notifier);
    final ok = await controller.updateTerms(tenancy.id, terms);
    if (!context.mounted) return;
    if (ok) {
      context.showSuccess('Tenancy terms updated');
    } else {
      context.showError(controller.errorMessage);
    }
  }
}

class _MonthSwitcher extends ConsumerWidget {
  const _MonthSwitcher({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    final notifier = ref.read(rentMonthProvider.notifier);

    return Row(
      children: [
        IconButton(
          tooltip: 'Previous month',
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: () => notifier.state = DateTime(month.year, month.month - 1),
        ),
        Expanded(
          child: Center(
            child: Text(month.monthLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
        IconButton(
          tooltip: 'Next month',
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: isCurrent ? null : () => notifier.state = DateTime(month.year, month.month + 1),
        ),
      ],
    );
  }
}
