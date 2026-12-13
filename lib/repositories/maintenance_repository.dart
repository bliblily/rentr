import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/app/router/route_names.dart';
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
    await InAppNotifier.send(
      _db,
      recipientId: ownerId,
      type: 'maintenance_request',
      category: 'rent',
      title: 'New maintenance request',
      body:
          '${request.tenantName} reported "${request.title}" for '
          '${request.roomLabel}.',
      link: RouteNames.ownerMaintenance,
      houseId: request.houseId,
      sourceId: request.id,
    );
  }

  Future<void> updateStatus(
    String requestId,
    RequestStatus status, {
    String? ownerNote,
  }) async {
    await _col.doc(requestId).update({
      'status': status.value,
      if (ownerNote != null) 'ownerNote': ownerNote,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    final snapshot = await _col.doc(requestId).get();
    if (!snapshot.exists) return;
    final request = MaintenanceRequest.fromDoc(snapshot);
    await InAppNotifier.send(
      _db,
      recipientId: request.tenantId,
      type: 'maintenance_completed',
      category: 'rent',
      title: 'Maintenance update',
      body: 'Your request "${request.title}" is now ${status.label}.',
      link: RouteNames.tenantRequests,
      houseId: request.houseId,
      sourceId: requestId,
    );
  }

  List<MaintenanceRequest> _newestFirst(
    QuerySnapshot<Map<String, dynamic>> s,
  ) => FirestoreConverters.sortedByDate(
    s.docs.map(MaintenanceRequest.fromDoc),
    (r) => r.createdAt,
  );
}
