import 'package:cloud_firestore/cloud_firestore.dart';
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
    await _col.add({
      ...announcement.toMap(),
      'ownerId': FirestoreConverters.string(house.data()?['ownerId']),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String announcementId) =>
      _col.doc(announcementId).delete();
}
