import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';

import '../../dashboard/providers/dashboard_providers.dart';

/// Every payment record of a house, newest month first. Tap one to correct it.
class OwnerPaymentHistoryScreen extends ConsumerWidget {
  const OwnerPaymentHistoryScreen({super.key, required this.houseId});

  final String houseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment history')),
      body: ref.watch(housePaymentsProvider(houseId)).when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(error: e),
            data: (list) => list.isEmpty
                ? const EmptyState(
                    title: 'No payments recorded yet',
                    message: 'Payments you record on the Rent tab are listed here.',
                    icon: Icons.receipt_long_outlined,
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                    children: [
                      for (final p in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoListTile(
                            title: '${p.tenantName} · ${p.roomLabel}',
                            subtitle: [
                              Formatters.monthKeyLabel(p.month),
                              '${p.amountPaid.peso} of ${p.amountDue.peso}',
                              if (p.waterBill > 0) 'Water ${p.waterBill.peso}',
                              if (p.electricityBill > 0)
                                'Electricity ${p.electricityBill.peso}',
                              if (p.otherDues > 0) 'Other dues ${p.otherDues.peso}',
                              if (p.method != null) p.method!.label,
                            ].join(' · '),
                            trailing: StatusBadge.payment(p.status),
                            onTap: () => context.push(
                              RouteNames.ownerRecordPayment(p.tenancyId, p.month),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
    );
  }
}
