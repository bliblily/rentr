import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class InquiryRepository {
  InquiryRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection(FirestorePaths.inquiries);

  Stream<List<Inquiry>> watchForHouse(String houseId) =>
      _col.where('houseId', isEqualTo: houseId).snapshots().map(_newestFirst);

  Stream<List<Inquiry>> watchForTenant(String tenantId) =>
      _col.where('tenantId', isEqualTo: tenantId).snapshots().map(_newestFirst);

  Future<void> send(Inquiry inquiry) async {
    final house = await _db.collection(FirestorePaths.houses).doc(inquiry.houseId).get();
    await _col.add({
      ...inquiry.toMap(),
      'ownerId': FirestoreConverters.string(house.data()?['ownerId']),
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markRead(String inquiryId) => _col.doc(inquiryId).update({'isRead': true});

  /// The owner answers an inquiry (this also marks it read).
  Future<void> reply(String inquiryId, String text) => _col.doc(inquiryId).update({
        'reply': text,
        'repliedAt': FieldValue.serverTimestamp(),
        'isRead': true,
      });

  List<Inquiry> _newestFirst(QuerySnapshot<Map<String, dynamic>> s) =>
      FirestoreConverters.sortedByDate(s.docs.map(Inquiry.fromDoc), (i) => i.createdAt);
}
