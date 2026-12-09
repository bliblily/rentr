import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';

import '../../rooms/providers/room_providers.dart';
import '../../tenants/providers/tenant_providers.dart';
import '../widgets/monthly_dues_form.dart';

/// Loads a tenancy, room and the selected month's record for dues editing.
class UpdateDuesScreen extends ConsumerWidget {
  const UpdateDuesScreen({
    super.key,
    required this.tenancyId,
    required this.month,
  });

  final String tenancyId;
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

    final room = ref.watch(
      roomByIdProvider((houseId: t.houseId, roomId: t.roomId)),
    );
    if (room.hasError) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: room.error!),
      );
    }
    if (!room.hasValue) return const Scaffold(body: LoadingView());

    final r = room.valueOrNull;
    if (r == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(title: 'Room not found'),
      );
    }

    PaymentRecord? existing;
    for (final record in payments.valueOrNull!) {
      if (record.month == month) existing = record;
    }
    return MonthlyDuesForm(
      tenancy: t,
      room: r,
      month: month,
      existing: existing,
    );
  }
}
