import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

/// Applying and reviewing. Approving (which creates the tenancy) lives in TenancyRepository.
class ApplicationRepository {
  ApplicationRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.applications);

  Stream<List<Application>> watchForTenant(String tenantId) => _col
      .where('tenantId', isEqualTo: tenantId)
      .snapshots()
      .map(
        (s) => FirestoreConverters.sortedByDate(
          s.docs.map(Application.fromDoc),
          (a) => a.createdAt,
        ),
      );

  Stream<List<Application>> watchPendingForHouse(
    String houseId,
    String ownerId,
  ) => _col
      .where('houseId', isEqualTo: houseId)
      .where('ownerId', isEqualTo: ownerId)
      .where('status', isEqualTo: ApplicationStatus.applied.value)
      .snapshots()
      .map(
        (s) => FirestoreConverters.sortedByDate(
          s.docs.map(Application.fromDoc),
          (a) => a.createdAt,
        ),
      );

  Future<void> apply(Application application) async {
    final house = await _db
        .collection(FirestorePaths.houses)
        .doc(application.houseId)
        .get();
    final ownerId = FirestoreConverters.string(house.data()?['ownerId']);
    final existing = await _col
        .where('tenantId', isEqualTo: application.tenantId)
        .where('roomId', isEqualTo: application.roomId)
        .where('status', isEqualTo: ApplicationStatus.applied.value)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw const AppException('You already applied for this room.');
    }
    final ref = await _col.add({
      ...application.toMap(),
      'ownerId': ownerId,
      'status': ApplicationStatus.applied.value,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await InAppNotifier.send(
      _db,
      recipientId: ownerId,
      type: 'application_update',
      category: 'rent',
      title: 'New application',
      body:
          '${application.tenantName} applied for ${application.roomLabel} '
          'at ${application.houseName}.',
      link: RouteNames.ownerHome,
      houseId: application.houseId,
      sourceId: ref.id,
    );
    await InAppNotifier.send(
      _db,
      recipientId: application.tenantId,
      type: 'application_update',
      category: 'rent',
      title: 'Application sent',
      body:
          'Your application for ${application.roomLabel} at '
          '${application.houseName} is waiting for the owner.',
      link: RouteNames.tenantApplications,
      houseId: application.houseId,
      sourceId: ref.id,
    );
  }

  Future<void> reject(String applicationId) async {
    final snapshot = await _col.doc(applicationId).get();
    final application = snapshot.exists ? Application.fromDoc(snapshot) : null;
    await _col.doc(applicationId).update({
      'status': ApplicationStatus.rejected.value,
    });
    if (application == null) return;
    await InAppNotifier.send(
      _db,
      recipientId: application.tenantId,
      type: 'application_update',
      category: 'rent',
      title: 'Application update',
      body:
          'Your application for ${application.roomLabel} at '
          '${application.houseName} was not approved.',
      link: RouteNames.tenantApplications,
      houseId: application.houseId,
      sourceId: applicationId,
    );
  }

  /// Tenant cancels their own pending application.
  Future<void> withdraw(String applicationId) => _col.doc(applicationId).update(
    {'status': ApplicationStatus.closed.value},
  );
}
