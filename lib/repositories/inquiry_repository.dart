import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/app/router/route_names.dart';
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
    final ownerId = FirestoreConverters.string(house.data()?['ownerId']);
    final ref = await _col.add({
      ...inquiry.toMap(),
      'ownerId': ownerId,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await InAppNotifier.send(
      _db,
      recipientId: ownerId,
      type: 'inquiry',
      category: 'news',
      title: 'New inquiry',
      body:
          '${inquiry.tenantName} asked about ${inquiry.houseName}: '
          '${_shorten(inquiry.message)}',
      link: RouteNames.ownerInquiries,
      houseId: inquiry.houseId,
      sourceId: ref.id,
    );
  }

  Future<void> markRead(String inquiryId) =>
      _col.doc(inquiryId).update({'isRead': true});

  Stream<List<InquiryMessage>> watchMessages(String inquiryId) =>
      _messages(inquiryId)
          .orderBy('createdAt')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs.map(InquiryMessage.fromDoc).toList(),
          );

  Future<void> sendMessage({
    required String inquiryId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    await _messages(inquiryId).add({
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final snapshot = await _col.doc(inquiryId).get();
    if (!snapshot.exists) return;
    final inquiry = Inquiry.fromDoc(snapshot);
    final isTenant = senderId == inquiry.tenantId;
    final ownerId = FirestoreConverters.string(snapshot.data()?['ownerId']);
    final recipient = isTenant ? ownerId : inquiry.tenantId;
    await InAppNotifier.send(
      _db,
      recipientId: recipient,
      type: 'inquiry_message',
      category: 'news',
      title: 'New message',
      body: '$senderName: ${_shorten(text)}',
      link: isTenant
          ? RouteNames.ownerInquiries
          : RouteNames.tenantApplications,
      houseId: inquiry.houseId,
      sourceId: inquiryId,
    );
  }

  static String _shorten(String text, {int max = 90}) {
    final clean = text.trim().replaceAll('\n', ' ');
    return clean.length <= max ? clean : '${clean.substring(0, max - 3)}...';
  }

  List<Inquiry> _newestFirst(QuerySnapshot<Map<String, dynamic>> s) =>
      FirestoreConverters.sortedByDate(
        s.docs.map(Inquiry.fromDoc),
        (i) => i.createdAt,
      );
}
