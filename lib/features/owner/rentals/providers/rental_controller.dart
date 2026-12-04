import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/repositories/repositories.dart';

/// A rent payment the owner encodes by hand.
class RecordPaymentDraft {
  const RecordPaymentDraft({
    required this.tenancy,
    required this.month,
    required this.amountDue,
    required this.amountPaid,
    this.method = PaymentMethod.cash,
    this.referenceNo,
    this.paidDate,
    this.notes,
    this.receipt = const [],
  });

  final Tenancy tenancy;

  /// Month key, e.g. "2026-11".
  final String month;
  final num amountDue;

  /// Total paid for the month so far (not just this payment).
  final num amountPaid;
  final PaymentMethod method;
  final String? referenceNo;
  final DateTime? paidDate;
  final String? notes;
  final List<PhotoItem> receipt;
}

class RentalController extends ActionNotifier {
  /// Creates or updates the month's record (one per tenancy per month).
  /// Method, reference and date are only kept when something was paid.
  Future<bool> recordPayment(RecordPaymentDraft d) => run(() async {
        final user = ref.read(appUserProvider).valueOrNull;
        if (user == null) throw const AppException('Please sign in again.');

        final t = d.tenancy;
        final id = PaymentRepository.idFor(t.id, d.month);
        final urls = await ref
            .read(cloudinaryServiceProvider)
            .resolvePhotos(d.receipt, folder: CloudinaryFolders.rentReceipt(id));
        final paid = d.amountPaid > 0;

        await ref.read(paymentRepositoryProvider).record(PaymentRecord(
              id: id,
              tenancyId: t.id,
              tenantId: t.tenantId,
              tenantName: t.tenantName,
              houseId: t.houseId,
              roomId: t.roomId,
              roomLabel: t.roomLabel,
              month: d.month,
              amountDue: d.amountDue,
              amountPaid: d.amountPaid,
              method: paid ? d.method : null,
              referenceNo: paid ? d.referenceNo : null,
              paidDate: paid ? d.paidDate : null,
              notes: d.notes,
              receiptUrl: urls.isEmpty ? null : urls.first,
              recordedBy: user.uid,
            ));
      });

  /// Removes a mistaken record.
  Future<bool> deletePayment(String paymentId) =>
      run(() => ref.read(paymentRepositoryProvider).delete(paymentId));
}

final rentalControllerProvider =
    AsyncNotifierProvider<RentalController, void>(RentalController.new);
