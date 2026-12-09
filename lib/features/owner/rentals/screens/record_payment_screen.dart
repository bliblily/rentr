import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';

import '../../tenants/providers/tenant_providers.dart';
import '../widgets/payment_form.dart';

/// Loads the tenancy and the month's existing record (if any), then shows the form.
class RecordPaymentScreen extends ConsumerWidget {
  const RecordPaymentScreen({
    super.key,
    required this.tenancyId,
    required this.month,
  });

  final String tenancyId;

  /// Month key, e.g. "2026-11".
  final String month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenancy = ref.watch(tenancyByIdProvider(tenancyId));
    final payments = ref.watch(tenancyPaymentsProvider(tenancyId));

    final error = tenancy.error ?? payments.error;
    if (error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: error),
      );
    }
    if (!tenancy.hasValue || !payments.hasValue) {
      return const Scaffold(body: LoadingView());
    }

    final t = tenancy.valueOrNull;
    if (t == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(title: 'Tenant not found'),
      );
    }

    PaymentRecord? existing;
    for (final p in payments.valueOrNull!) {
      if (p.month == month) existing = p;
    }
    return PaymentForm(tenancy: t, month: month, existing: existing);
  }
}
