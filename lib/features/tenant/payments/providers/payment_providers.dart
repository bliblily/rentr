import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// Payment records the owner encoded for this tenant.
final myPaymentsProvider = StreamProvider.autoDispose<List<PaymentRecord>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(paymentRepositoryProvider).watchForTenant(uid);
});

/// One month of the tenant's rent: what was due, what was paid, and the status.
class LedgerLine {
  const LedgerLine({
    required this.monthStart,
    required this.due,
    required this.paid,
    required this.status,
    this.record,
  });

  final DateTime monthStart;
  final num due;
  final num paid;
  final PaymentStatus status;
  final PaymentRecord? record;

  num get balance => (due - paid).clamp(0, double.infinity);
}

/// Months from move-in (at most the last 12) up to the current month, newest first.
/// Months the owner has not recorded yet count as unpaid.
final tenantLedgerProvider = Provider.autoDispose<AsyncValue<List<LedgerLine>>>((ref) {
  final tenancy = ref.watch(activeTenancyProvider);
  final payments = ref.watch(myPaymentsProvider);

  for (final a in <AsyncValue<Object?>>[tenancy, payments]) {
    if (a.hasError) {
      return AsyncError<List<LedgerLine>>(a.error!, a.stackTrace ?? StackTrace.current);
    }
  }
  if (!tenancy.hasValue || !payments.hasValue) return const AsyncLoading<List<LedgerLine>>();

  final t = tenancy.valueOrNull;
  if (t == null) return const AsyncData(<LedgerLine>[]);

  final now = DateTime.now();
  final current = DateTime(now.year, now.month);
  final floor = DateTime(now.year, now.month - 11);
  final moveIn = t.moveInDate;
  var start = moveIn == null ? current : DateTime(moveIn.year, moveIn.month);
  if (start.isBefore(floor)) start = floor;

  final byMonth = {for (final p in payments.valueOrNull!) p.month: p};
  final lines = <LedgerLine>[];
  for (var m = current; !m.isBefore(start); m = DateTime(m.year, m.month - 1)) {
    final record = byMonth[m.monthKey];
    lines.add(LedgerLine(
      monthStart: m,
      due: record?.amountDue ?? t.monthlyRate,
      paid: record?.amountPaid ?? 0,
      status: t.paymentStatusFor(m, record, now),
      record: record,
    ));
  }
  return AsyncData(lines);
});
