import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/payment_providers.dart';
import '../widgets/balance_card.dart';
import '../widgets/payment_record_tile.dart';

/// Tenant Payments tab: balance, monthly rent, dues and payment records (read-only).
class TenantPaymentsScreen extends ConsumerWidget {
  const TenantPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenancy = ref.watch(activeTenancyProvider).valueOrNull;
    final ledger = ref.watch(tenantLedgerProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Text('Payments', style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
        const SizedBox(height: 4),
        Text('Your owner records each payment you make.', style: AppTextStyles.caption),
        const SizedBox(height: 16),
        ledger.when(
          loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
          error: (e, _) => ErrorView(error: e),
          data: (lines) {
            if (tenancy == null || lines.isEmpty) {
              return const EmptyState(
                title: 'No payments yet',
                icon: Icons.receipt_long_outlined,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BalanceCard(lines: lines, dueDay: tenancy.dueDay),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Payment records'),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PaymentRecordTile(line: line),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
