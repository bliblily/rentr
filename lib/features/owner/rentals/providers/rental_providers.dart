import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

import '../../dashboard/providers/dashboard_providers.dart';

/// First day of the month shown on the Rent tab.
final rentMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

/// One tenant's rent for one month.
class RentRow {
  const RentRow({required this.tenancy, required this.month, this.record});

  final Tenancy tenancy;
  final DateTime month;

  /// Null until the owner records something for this month.
  final PaymentRecord? record;

  num get due => record?.amountDue ?? tenancy.monthlyRate;
  num get paid => record?.amountPaid ?? 0;

  PaymentStatus statusAt(DateTime now) => tenancy.paymentStatusFor(month, record, now);
}

class RentSummary {
  const RentSummary({
    required this.rows,
    required this.expected,
    required this.collected,
    required this.paidCount,
  });

  final List<RentRow> rows;
  final num expected;
  final num collected;
  final int paidCount;

  double get progress => expected <= 0 ? 0 : (collected / expected).clamp(0.0, 1.0).toDouble();
}

/// Rent status of every active tenant of a house for the selected month.
/// Overdue first, then partial, unpaid and paid.
final rentSummaryProvider =
    Provider.autoDispose.family<AsyncValue<RentSummary>, String>((ref, houseId) {
  final tenancies = ref.watch(houseTenanciesProvider(houseId));
  final payments = ref.watch(housePaymentsProvider(houseId));
  final month = ref.watch(rentMonthProvider);

  for (final a in <AsyncValue<Object?>>[tenancies, payments]) {
    if (a.hasError) {
      return AsyncError<RentSummary>(a.error!, a.stackTrace ?? StackTrace.current);
    }
  }
  if (!tenancies.hasValue || !payments.hasValue) return const AsyncLoading<RentSummary>();

  final now = DateTime.now();
  final nextMonth = DateTime(month.year, month.month + 1);
  final recordByTenancy = {
    for (final p in payments.valueOrNull!)
      if (p.month == month.monthKey) p.tenancyId: p,
  };

  final rows = [
    for (final t in tenancies.valueOrNull!)
      if (t.moveInDate == null || t.moveInDate!.isBefore(nextMonth))
        RentRow(tenancy: t, month: month, record: recordByTenancy[t.id]),
  ];

  const rank = {
    PaymentStatus.overdue: 0,
    PaymentStatus.partial: 1,
    PaymentStatus.unpaid: 2,
    PaymentStatus.paid: 3,
  };
  rows.sort((a, b) {
    final byStatus = rank[a.statusAt(now)]!.compareTo(rank[b.statusAt(now)]!);
    return byStatus != 0 ? byStatus : a.tenancy.roomLabel.compareTo(b.tenancy.roomLabel);
  });

  return AsyncData(RentSummary(
    rows: rows,
    expected: rows.fold<num>(0, (sum, r) => sum + r.due),
    collected: rows.fold<num>(0, (sum, r) => sum + r.paid),
    paidCount: rows.where((r) => r.statusAt(now) == PaymentStatus.paid).length,
  ));
});
