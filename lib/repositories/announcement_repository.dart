import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class AnnouncementRepository {
  AnnouncementRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.announcements);

  Stream<List<Announcement>> watchForHouse(String houseId) => _col
      .where('houseId', isEqualTo: houseId)
      .snapshots()
      .map(
        (s) => FirestoreConverters.sortedByDate(
          s.docs.map(Announcement.fromDoc),
          (a) => a.createdAt,
        ),
      );

  Stream<List<Announcement>> watchForOwnerHouse(
    String houseId,
    String ownerId,
  ) => _col
      .where('houseId', isEqualTo: houseId)
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map(
        (s) => FirestoreConverters.sortedByDate(
          s.docs.map(Announcement.fromDoc),
          (a) => a.createdAt,
        ),
      );

  Future<void> create(Announcement announcement) async {
    final house = await _db
        .collection(FirestorePaths.houses)
        .doc(announcement.houseId)
        .get();
    final ref = await _col.add({
      ...announcement.toMap(),
      'ownerId': FirestoreConverters.string(house.data()?['ownerId']),
      'createdAt': FieldValue.serverTimestamp(),
    });

    final tenancies = await _db
        .collection(FirestorePaths.tenancies)
        .where('houseId', isEqualTo: announcement.houseId)
        .where('status', isEqualTo: TenancyStatus.active.value)
        .get();
    final recipients = tenancies.docs
        .map((doc) => FirestoreConverters.string(doc.data()['tenantId']))
        .where((id) => id.isNotEmpty);
    await InAppNotifier.sendMany(
      _db,
      recipientIds: recipients,
      type: 'announcement',
      category: 'news',
      title: 'New announcement',
      body: announcement.body.isEmpty ? announcement.title : announcement.body,
      link: RouteNames.tenantAnnouncements,
      houseId: announcement.houseId,
      sourceId: ref.id,
    );
  }

  Future<void> delete(String announcementId) =>
      _col.doc(announcementId).delete();
}
