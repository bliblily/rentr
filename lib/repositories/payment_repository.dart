import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

/// Rent payments, encoded manually by the owner. No payment gateway.
/// One record per tenancy per month: the id is tenancyId_yyyy-MM, so recording
/// another payment for the same month updates that record.
class PaymentRepository {
  PaymentRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection(FirestorePaths.payments);

  static String idFor(String tenancyId, String month) => '${tenancyId}_$month';

  Stream<List<PaymentRecord>> watchForTenant(String tenantId) =>
      _col.where('tenantId', isEqualTo: tenantId).snapshots().map(_byMonthDesc);

  Stream<List<PaymentRecord>> watchForHouse(String houseId) =>
      _col.where('houseId', isEqualTo: houseId).snapshots().map(_byMonthDesc);

  Stream<List<PaymentRecord>> watchForTenancy(String tenancyId) =>
      _col.where('tenancyId', isEqualTo: tenancyId).snapshots().map(_byMonthDesc);

  /// Creates or updates the month's record. [record.recordedBy] must be the owner uid.
  Future<void> record(PaymentRecord record) async {
    final house = await _db.collection(FirestorePaths.houses).doc(record.houseId).get();
    final ownerId = FirestoreConverters.string(house.data()?['ownerId']);
    final ref = _col.doc(idFor(record.tenancyId, record.month));
    final existing = await ref.get();
    await ref.set({
      ...record.toMap(),
      'ownerId': ownerId,
      if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Removes a mistaken entry.
  Future<void> delete(String paymentId) => _col.doc(paymentId).delete();

  List<PaymentRecord> _byMonthDesc(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map(PaymentRecord.fromDoc).toList()..sort((a, b) => b.month.compareTo(a.month));
}
