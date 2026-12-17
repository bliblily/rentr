import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class HouseRepository {
  HouseRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.houses);

  Stream<List<BoardingHouse>> watchOwnerHouses(String ownerId) => _col
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map(
        (s) => FirestoreConverters.sortedByDate(
          s.docs.map(BoardingHouse.fromDoc),
          (h) => h.createdAt,
          newestFirst: false,
        ),
      );

  /// Houses tenants can browse.
  Stream<List<BoardingHouse>> watchPublishedHouses() => _col
      .where('isPublished', isEqualTo: true)
      .snapshots()
      .map(
        (s) => FirestoreConverters.sortedByDate(
          s.docs.map(BoardingHouse.fromDoc),
          (h) => h.createdAt,
        ),
      );

  Stream<BoardingHouse?> watchHouse(String houseId) => _col
      .doc(houseId)
      .snapshots()
      .map((d) => d.exists ? BoardingHouse.fromDoc(d) : null);

  Future<BoardingHouse?> getHouse(String houseId) async {
    final d = await _col.doc(houseId).get();
    return d.exists ? BoardingHouse.fromDoc(d) : null;
  }

  /// Reserve an id before saving, so photos can be uploaded to this house's Cloudinary folder.
  String newId() => _col.doc().id;

  /// Saves a new house whose id came from [newId].
  Future<void> create(BoardingHouse house) => _col.doc(house.id).set({
    ...house.toMap(),
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> update(BoardingHouse house) async {
    final ref = _col.doc(house.id);
    final before = await ref.get();
    final wasPublished = before.data()?['isPublished'] as bool? ?? true;
    final activeTenancies = await _db
        .collection(FirestorePaths.tenancies)
        .where('houseId', isEqualTo: house.id)
        .where('ownerId', isEqualTo: house.ownerId)
        .where('status', isEqualTo: TenancyStatus.active.value)
        .get();
    final houseData = {
      ...house.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (activeTenancies.docs.isEmpty) {
      await ref.update(houseData);
    } else {
      for (var start = 0; start < activeTenancies.docs.length; start += 499) {
        final batch = _db.batch();
        if (start == 0) batch.update(ref, houseData);
        for (final tenancy in activeTenancies.docs.skip(start).take(499)) {
          batch.update(tenancy.reference, {'houseName': house.name});
        }
        await batch.commit();
      }
    }
    if (wasPublished != house.isPublished) {
      await _syncRoomsPublished(house.id, house.isPublished);
    }
  }

  Future<void> setPublished(String houseId, bool published) async {
    await _col.doc(houseId).update({'isPublished': published});
    await _syncRoomsPublished(houseId, published);
  }

  /// Rooms carry `housePublished` so tenant browse queries can be authorized
  /// per room without a parent-document lookup.
  Future<void> _syncRoomsPublished(String houseId, bool published) async {
    final rooms = await _col
        .doc(houseId)
        .collection(FirestorePaths.rooms)
        .get();
    if (rooms.docs.isEmpty) return;
    final batch = _db.batch();
    for (final d in rooms.docs) {
      batch.update(d.reference, {'housePublished': published});
    }
    await batch.commit();
  }

  /// Deletes the house with its rooms, applications, maintenance requests,
  /// announcements and inquiries. Active tenancies are ended, payment records are kept.
  /// Photos stay in Cloudinary (deleting needs the API secret: use a Cloud Function).
  Future<void> deleteCascade(String houseId) async {
    await _deleteAll(_col.doc(houseId).collection(FirestorePaths.rooms));
    for (final name in [
      FirestorePaths.applications,
      FirestorePaths.maintenanceRequests,
      FirestorePaths.announcements,
      FirestorePaths.inquiries,
    ]) {
      await _deleteAll(
        _db.collection(name).where('houseId', isEqualTo: houseId),
      );
    }
    final active = await _db
        .collection(FirestorePaths.tenancies)
        .where('houseId', isEqualTo: houseId)
        .where('status', isEqualTo: TenancyStatus.active.value)
        .get();
    if (active.docs.isNotEmpty) {
      final batch = _db.batch();
      for (final d in active.docs) {
        batch.update(d.reference, {
          'status': TenancyStatus.ended.value,
          'endedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
    await _col.doc(houseId).delete();
  }

  /// Deletes everything a query returns, in batches (Firestore allows 500 writes per batch).
  Future<void> _deleteAll(Query<Map<String, dynamic>> query) async {
    while (true) {
      final snap = await query.limit(400).get();
      if (snap.docs.isEmpty) return;
      final batch = _db.batch();
      for (final d in snap.docs) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }
}
