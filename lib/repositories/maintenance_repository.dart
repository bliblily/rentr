import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class MaintenanceRepository {
  MaintenanceRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.maintenanceRequests);

  Stream<List<MaintenanceRequest>> watchForHouse(
    String houseId,
    String ownerId,
  ) => _col
      .where('houseId', isEqualTo: houseId)
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map(_newestFirst);

  Stream<List<MaintenanceRequest>> watchForTenant(String tenantId) =>
      _col.where('tenantId', isEqualTo: tenantId).snapshots().map(_newestFirst);

  /// Reserve an id before saving, so photos can be uploaded to this request's folder.
  String newId() => _col.doc().id;

  Stream<MaintenanceRequest?> watchRequest(String requestId) => _col
      .doc(requestId)
      .snapshots()
      .map((d) => d.exists ? MaintenanceRequest.fromDoc(d) : null);

  /// Saves a request whose id came from [newId]. Upload photos first and pass the URLs.
  /// The owner id is stored here so security rules and owner queries can authorize it.
  Future<void> create(MaintenanceRequest request) async {
    final house = await _db
        .collection(FirestorePaths.houses)
        .doc(request.houseId)
        .get();
    final ownerId = FirestoreConverters.string(house.data()?['ownerId']);
    await _col.doc(request.id).set({
      ...request.toMap(),
      'ownerId': ownerId,
      'status': RequestStatus.open.value,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateStatus(
    String requestId,
    RequestStatus status, {
    String? ownerNote,
  }) => _col.doc(requestId).update({
    'status': status.value,
    if (ownerNote != null) 'ownerNote': ownerNote,
    'updatedAt': FieldValue.serverTimestamp(),
  });

  List<MaintenanceRequest> _newestFirst(
    QuerySnapshot<Map<String, dynamic>> s,
  ) => FirestoreConverters.sortedByDate(
    s.docs.map(MaintenanceRequest.fromDoc),
    (r) => r.createdAt,
  );
}
