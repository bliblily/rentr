import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class RoomRepository {
  RoomRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _rooms(String houseId) => _db
      .collection(FirestorePaths.houses)
      .doc(houseId)
      .collection(FirestorePaths.rooms);

  Stream<List<Room>> watchRooms(String houseId) =>
      _rooms(houseId).snapshots().map((s) => _sorted(s.docs.map(Room.fromDoc)));

  Stream<List<Room>> watchVacantRooms(String houseId) => _rooms(houseId)
      .where('status', isEqualTo: RoomStatus.vacant.value)
      // Firestore rules only expose published houses' rooms, so the query must
      // carry the same constraint or it is rejected as a whole.
      .where('housePublished', isEqualTo: true)
      .snapshots()
      .map((s) => _sorted(s.docs.map(Room.fromDoc)));

  /// Vacant rooms across all houses (collection group query), used by Browse
  /// to show vacancy counts and starting prices.
  ///
  /// Needs the collection-group index declared in
  /// `firebase/firestore.indexes.json` (`rooms`: status + housePublished).
  Stream<List<Room>> watchAllVacantRooms() => _db
      .collectionGroup(FirestorePaths.rooms)
      .where('status', isEqualTo: RoomStatus.vacant.value)
      // Matches the collection-group read rule, so tenants only see rooms of
      // published houses.
      .where('housePublished', isEqualTo: true)
      .snapshots()
      .map((s) => s.docs.map(Room.fromDoc).toList());

  Stream<Room?> watchRoom(String houseId, String roomId) => _rooms(
    houseId,
  ).doc(roomId).snapshots().map((d) => d.exists ? Room.fromDoc(d) : null);

  Future<Room?> getRoom(String houseId, String roomId) async {
    final d = await _rooms(houseId).doc(roomId).get();
    return d.exists ? Room.fromDoc(d) : null;
  }

  /// Reserve an id before saving, so photos can be uploaded to this room's Cloudinary folder.
  String newId(String houseId) => _rooms(houseId).doc().id;

  /// Saves a new room whose id came from [newId].
  Future<void> create(Room room) async {
    // Denormalized so security rules can check ownership/publishing without a lookup.
    final house = await _db
        .collection(FirestorePaths.houses)
        .doc(room.houseId)
        .get();
    final data = house.data();
    await _rooms(room.houseId).doc(room.id).set({
      ...room.toMap(),
      'ownerId': FirestoreConverters.string(data?['ownerId']),
      'housePublished': data?['isPublished'] as bool? ?? true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(Room room, {required String ownerId}) async {
    final roomRef = _rooms(room.houseId).doc(room.id);
    final previousRoom = await roomRef.get();
    final previousRate = FirestoreConverters.number(
      previousRoom.data()?['monthlyRate'],
    );
    final rateChanged = previousRate != room.monthlyRate;
    final activeTenancies = await _db
        .collection(FirestorePaths.tenancies)
        .where('houseId', isEqualTo: room.houseId)
        .where('ownerId', isEqualTo: ownerId)
        .where('status', isEqualTo: TenancyStatus.active.value)
        .get();
    final batch = _db.batch();
    batch.update(roomRef, room.toMap());
    for (final tenancy in activeTenancies.docs) {
      if (FirestoreConverters.string(tenancy.data()['roomId']) == room.id) {
        final tenancyUpdate = <String, dynamic>{
          'roomLabel': room.label,
          if (rateChanged) 'monthlyRate': room.monthlyRate,
        };
        batch.update(tenancy.reference, tenancyUpdate);
      }
    }
    await batch.commit();
  }

  Future<void> setStatus(String houseId, String roomId, RoomStatus status) =>
      _rooms(houseId).doc(roomId).update({'status': status.value});

  Future<void> delete(String houseId, String roomId) =>
      _rooms(houseId).doc(roomId).delete();

  /// "Room 2" before "Room 10".
  List<Room> _sorted(Iterable<Room> rooms) =>
      rooms.toList()..sort((a, b) => _natural(a.label, b.label));

  static int _natural(String a, String b) {
    final na = int.tryParse(RegExp(r'\d+').firstMatch(a)?.group(0) ?? '');
    final nb = int.tryParse(RegExp(r'\d+').firstMatch(b)?.group(0) ?? '');
    if (na != null && nb != null && na != nb) return na.compareTo(nb);
    return a.toLowerCase().compareTo(b.toLowerCase());
  }
}
