import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class InquiryRepository {
  InquiryRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.inquiries);

  CollectionReference<Map<String, dynamic>> _messages(String inquiryId) =>
      _col.doc(inquiryId).collection(FirestorePaths.inquiryMessages);

  Stream<List<Inquiry>> watchForHouse(String houseId, String ownerId) => _col
      .where('houseId', isEqualTo: houseId)
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map(_newestFirst);

  Stream<List<Inquiry>> watchForTenant(String tenantId) =>
      _col.where('tenantId', isEqualTo: tenantId).snapshots().map(_newestFirst);

  Future<void> send(Inquiry inquiry) async {
    final house = await _db
        .collection(FirestorePaths.houses)
        .doc(inquiry.houseId)
        .get();
    await _col.add({
      ...inquiry.toMap(),
      'ownerId': FirestoreConverters.string(house.data()?['ownerId']),
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markRead(String inquiryId) =>
      _col.doc(inquiryId).update({'isRead': true});

  Stream<List<InquiryMessage>> watchMessages(String inquiryId) => _messages(
    inquiryId,
  ).orderBy('createdAt').snapshots().map(
    (snapshot) => snapshot.docs.map(InquiryMessage.fromDoc).toList(),
  );

  Future<void> sendMessage({
    required String inquiryId,
    required String senderId,
    required String senderName,
    required String text,
  }) => _messages(inquiryId).add({
    'senderId': senderId,
    'senderName': senderName,
    'text': text,
    'createdAt': FieldValue.serverTimestamp(),
  });

  List<Inquiry> _newestFirst(QuerySnapshot<Map<String, dynamic>> s) =>
      FirestoreConverters.sortedByDate(
        s.docs.map(Inquiry.fromDoc),
        (i) => i.createdAt,
      );
}
