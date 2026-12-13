import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

/// Rent payments, encoded manually by the owner. No payment gateway.
/// One record per tenancy per month: the id is tenancyId_yyyy-MM, so recording
/// another payment for the same month updates that record.
class PaymentRepository {
  PaymentRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.payments);

  static String idFor(String tenancyId, String month) => '${tenancyId}_$month';

  Stream<List<PaymentRecord>> watchForTenant(String tenantId) =>
      _col.where('tenantId', isEqualTo: tenantId).snapshots().map(_byMonthDesc);

  Stream<List<PaymentRecord>> watchForHouse(String houseId, String ownerId) =>
      _col
          .where('houseId', isEqualTo: houseId)
          .where('ownerId', isEqualTo: ownerId)
          .snapshots()
          .map(_byMonthDesc);

  Stream<List<PaymentRecord>> watchForTenancy(
    String tenancyId,
    String ownerId,
  ) => _col
      .where('tenancyId', isEqualTo: tenancyId)
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map(_byMonthDesc);

  /// Creates or updates the month's record. [record.recordedBy] must be the owner uid.
  Future<void> record(PaymentRecord record) async {
    final house = await _db
        .collection(FirestorePaths.houses)
        .doc(record.houseId)
        .get();
    final ownerId = FirestoreConverters.string(house.data()?['ownerId']);
    if (ownerId.isEmpty || ownerId != record.recordedBy) {
      throw const AppException(
        'You do not have permission to record this payment.',
      );
    }

    final ref = _col.doc(idFor(record.tenancyId, record.month));
    await ref.set({
      ...record.toMap(),
      'ownerId': ownerId,
      'createdAt': record.createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(record.createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await InAppNotifier.send(
      _db,
      recipientId: record.tenantId,
      type: 'payment_completed',
      category: 'rent',
      title: 'Payment recorded',
      body:
          'A payment of ${record.amountPaid.peso} was recorded for '
          '${record.month} (${record.roomLabel}).',
      link: RouteNames.tenantPayments,
      houseId: record.houseId,
      sourceId: ref.id,
    );
  }

  /// Updates the month's variable dues without changing the saved payment.
  Future<void> updateDues({
    required Tenancy tenancy,
    required String month,
    required String ownerId,
    required num waterBill,
    required num electricityBill,
    required num otherDues,
    DateTime? createdAt,
  }) async {
    final house = await _db
        .collection(FirestorePaths.houses)
        .doc(tenancy.houseId)
        .get();
    final actualOwnerId = FirestoreConverters.string(house.data()?['ownerId']);
    if (actualOwnerId != ownerId) {
      throw const AppException(
        'You do not have permission to update these dues.',
      );
    }

    final ref = _col.doc(idFor(tenancy.id, month));
    final amountDue =
        tenancy.monthlyRate + waterBill + electricityBill + otherDues;
    await ref.set({
      'tenancyId': tenancy.id,
      'tenantId': tenancy.tenantId,
      'tenantName': tenancy.tenantName,
      'houseId': tenancy.houseId,
      'roomId': tenancy.roomId,
      'roomLabel': tenancy.roomLabel,
      'month': month,
      'amountDue': amountDue,
      'waterBill': waterBill,
      'electricityBill': electricityBill,
      'otherDues': otherDues,
      'ownerId': ownerId,
      'recordedBy': ownerId,
      'status': PaymentRecord.statusFor(amountDue, 0).value,
      'duesUpdatedAt': FieldValue.serverTimestamp(),
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await InAppNotifier.send(
      _db,
      recipientId: tenancy.tenantId,
      type: 'dues_posted',
      category: 'rent',
      title: 'Dues updated',
      body:
          'Your dues for $month are ${amountDue.peso} '
          '(${tenancy.roomLabel}).',
      link: RouteNames.tenantPayments,
      houseId: tenancy.houseId,
      sourceId: ref.id,
    );
  }

  /// Removes a mistaken entry.
  Future<void> delete(String paymentId) => _col.doc(paymentId).delete();

  List<PaymentRecord> _byMonthDesc(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map(PaymentRecord.fromDoc).toList()
        ..sort((a, b) => b.month.compareTo(a.month));
}
