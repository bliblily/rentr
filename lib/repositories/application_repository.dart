import 'package:cloud_firestore/cloud_firestore.dart';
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
    await _col.add({
      ...application.toMap(),
      'ownerId': ownerId,
      'status': ApplicationStatus.applied.value,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> reject(String applicationId) => _col.doc(applicationId).update({
    'status': ApplicationStatus.rejected.value,
  });

  /// Tenant cancels their own pending application.
  Future<void> withdraw(String applicationId) => _col.doc(applicationId).update(
    {'status': ApplicationStatus.closed.value},
  );
}
