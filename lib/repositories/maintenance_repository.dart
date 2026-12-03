import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class MaintenanceRepository {
  MaintenanceRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.maintenanceRequests);

  Stream<List<MaintenanceRequest>> watchForHouse(String houseId) =>
      _col.where('houseId', isEqualTo: houseId).snapshots().map(_newestFirst);

  Stream<List<MaintenanceRequest>> watchForTenant(String tenantId) =>
      _col.where('tenantId', isEqualTo: tenantId).snapshots().map(_newestFirst);

  /// Returns the new request id. Upload photos first and pass the URLs in the model.
  Future<String> create(MaintenanceRequest request) async {
    final house = await _db.collection(FirestorePaths.houses).doc(request.houseId).get();
    final ownerId = FirestoreConverters.string(house.data()?['ownerId']);
    final ref = await _col.add({
      ...request.toMap(),
      'ownerId': ownerId,
      'status': RequestStatus.open.value,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> updateStatus(String requestId, RequestStatus status, {String? ownerNote}) =>
      _col.doc(requestId).update({
        'status': status.value,
        if (ownerNote != null) 'ownerNote': ownerNote,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  List<MaintenanceRequest> _newestFirst(QuerySnapshot<Map<String, dynamic>> s) =>
      FirestoreConverters.sortedByDate(s.docs.map(MaintenanceRequest.fromDoc), (r) => r.createdAt);
}
