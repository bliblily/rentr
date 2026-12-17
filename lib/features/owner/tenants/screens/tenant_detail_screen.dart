import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/tenant_providers.dart';
import '../providers/tenants_controller.dart';
import '../widgets/tenancy_terms_sheet.dart';

class OwnerTenantDetailScreen extends ConsumerWidget {
  const OwnerTenantDetailScreen({super.key, required this.tenancyId});

  final String tenancyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(tenancyByIdProvider(tenancyId))
        .when(
          loading: () => const Scaffold(body: LoadingView()),
          error: (e, _) => Scaffold(
            appBar: AppBar(),
            body: ErrorView(error: e),
          ),
          data: (tenancy) => tenancy == null
              ? Scaffold(
                  appBar: AppBar(),
                  body: const EmptyState(title: 'Tenant not found'),
                )
              : _Body(tenancy: tenancy),
        );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.tenancy});

  final Tenancy tenancy;

  Future<void> _showMenu(BuildContext context, WidgetRef ref) async {
    final choice = await BottomActionSheet.show<String>(
      context,
      title: tenancy.tenantName,
      actions: const [
        SheetAction(
          label: 'Message tenant',
          value: 'message',
          icon: Icons.chat_bubble_outline_rounded,
        ),
        SheetAction(
          label: 'Edit terms',
          value: 'edit',
          icon: Icons.edit_outlined,
        ),
        SheetAction(
          label: 'End tenancy',
          value: 'end',
          icon: Icons.logout_rounded,
          destructive: true,
        ),
      ],
    );
    if (!context.mounted || choice == null) return;

    if (choice == 'message') {
      context.push(RouteNames.ownerTenancyMessages(tenancy.id));
      return;
    }

    final controller = ref.read(tenantsControllerProvider.notifier);
    if (choice == 'edit') {
      final terms = await TenancyTermsSheet.show(
        context,
        title: 'Edit terms',
        confirmLabel: 'Save changes',
        defaultRate: tenancy.monthlyRate,
        defaultDueDay: tenancy.dueDay,
        defaultDeposit: tenancy.depositAmount,
        askMoveInDate: false,
      );
      if (terms == null || !context.mounted) return;
      final ok = await controller.updateTerms(tenancy.id, terms);
      if (!context.mounted) return;
      ok
          ? context.showSuccess('Terms updated')
          : context.showError(controller.errorMessage);
      return;
    }

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'End ${tenancy.tenantName}\'s tenancy?',
      message: '${tenancy.roomLabel} becomes vacant. Payment records are kept.',
      confirmLabel: 'End tenancy',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final ok = await controller.endTenancy(tenancy);
    if (!context.mounted) return;
    if (ok) {
      context.showSuccess('Tenancy ended');
      context.pop();
    } else {
      context.showError(controller.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(tenancyPaymentsProvider(tenancy.id));
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenant'),
        actions: [
          if (tenancy.isActive)
            IconButton(
              tooltip: 'More options',
              icon: const Icon(Icons.more_vert_rounded),
              onPressed: () => _showMenu(context, ref),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        children: [
          Row(
            children: [
              UserAvatar(name: tenancy.tenantName, radius: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tenancy.tenantName,
                      style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
                    ),
                    Text(
                      '${tenancy.roomLabel} · ${tenancy.houseName}',
                      style: AppTextStyles.caption,
                    ),
                    if (!tenancy.isActive) ...[
                      const SizedBox(height: 6),
                      const StatusBadge('Ended'),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppCard(
            child: Column(
              children: [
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
          const SizedBox(height: 24),
          const SectionHeader(title: 'Payment history'),
          payments.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: LoadingView(),
            ),
            error: (e, _) => ErrorView(error: e),
            data: (list) => list.isEmpty
                ? const EmptyState(
                    title: 'No payments recorded yet',
                    message: 'Payments you record will appear here.',
                    icon: Icons.receipt_long_outlined,
                  )
                : Column(
                    children: [
                      for (final p in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InfoListTile(
                            title: _monthLabel(p.month),
                            subtitle: [
                              '${p.amountPaid.peso} of ${p.amountDue.peso}',
                              if (p.waterBill > 0) 'Water ${p.waterBill.peso}',
                              if (p.electricityBill > 0)
                                'Electricity ${p.electricityBill.peso}',
                              if (p.otherDues > 0)
                                'Other dues ${p.otherDues.peso}',
                            ].join(' · '),
                            trailing: StatusBadge.payment(
                              p.statusAt(
                                now,
                                tenancy.dueDay,
                                dueDate: tenancy.dueDateFor(
                                  _paymentMonth(p.month),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// "2026-11" -> "November 2026"
  static String _monthLabel(String month) {
    final parts = month.split('-');
    final y = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final m = parts.length == 2 ? int.tryParse(parts[1]) : null;
    return (y == null || m == null) ? month : DateTime(y, m).monthLabel;
  }

  static DateTime _paymentMonth(String month) {
    final parts = month.split('-');
    final year = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final monthNumber = parts.length == 2 ? int.tryParse(parts[1]) : null;
    return year == null || monthNumber == null
        ? DateTime.now()
        : DateTime(year, monthNumber);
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
