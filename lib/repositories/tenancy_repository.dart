import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class TenancyRepository {
  TenancyRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.tenancies);

  DocumentReference<Map<String, dynamic>> _roomRef(
    String houseId,
    String roomId,
  ) => _db
      .collection(FirestorePaths.houses)
      .doc(houseId)
      .collection(FirestorePaths.rooms)
      .doc(roomId);

  /// Stored on the tenancy so security rules can authorize the owner without a lookup.
  Future<String> _ownerOf(String houseId) async {
    final house = await _db
        .collection(FirestorePaths.houses)
        .doc(houseId)
        .get();
    return FirestoreConverters.string(house.data()?['ownerId']);
  }

  /// The tenant's active tenancy, or null (guest).
  Stream<Tenancy?> watchActiveForTenant(String tenantId) => _col
      .where('tenantId', isEqualTo: tenantId)
      .where('status', isEqualTo: TenancyStatus.active.value)
      .limit(1)
      .snapshots()
      .map((s) => s.docs.isEmpty ? null : Tenancy.fromDoc(s.docs.first));

  Stream<List<Tenancy>> watchActiveForHouse(String houseId, String ownerId) =>
      _col
          .where('houseId', isEqualTo: houseId)
          .where('ownerId', isEqualTo: ownerId)
          .where('status', isEqualTo: TenancyStatus.active.value)
          .snapshots()
          .map(
            (s) =>
                s.docs.map(Tenancy.fromDoc).toList()
                  ..sort((a, b) => a.roomLabel.compareTo(b.roomLabel)),
          );

  Stream<List<Tenancy>> watchActiveForOwner(String ownerId) => _col
      .where('ownerId', isEqualTo: ownerId)
      .where('status', isEqualTo: TenancyStatus.active.value)
      .snapshots()
      .map(
        (s) => s.docs.map(Tenancy.fromDoc).toList()
          ..sort((a, b) {
            final houseOrder = a.houseName.compareTo(b.houseName);
            return houseOrder == 0
                ? a.roomLabel.compareTo(b.roomLabel)
                : houseOrder;
          }),
      );

  Stream<Tenancy?> watchTenancy(String tenancyId) => _col
      .doc(tenancyId)
      .snapshots()
      .map((d) => d.exists ? Tenancy.fromDoc(d) : null);

  Stream<List<TenancyMessage>> watchMessages(String tenancyId) => _col
      .doc(tenancyId)
      .collection(FirestorePaths.tenancyMessages)
      .orderBy('createdAt')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(TenancyMessage.fromDoc).toList());

  Future<void> sendMessage({
    required String tenancyId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    await _col.doc(tenancyId).collection(FirestorePaths.tenancyMessages).add({
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final snapshot = await _col.doc(tenancyId).get();
    if (!snapshot.exists) return;
    final tenancy = Tenancy.fromDoc(snapshot);
    final isTenant = senderId == tenancy.tenantId;
    final recipient = isTenant ? tenancy.ownerId : tenancy.tenantId;
    await InAppNotifier.send(
      _db,
      recipientId: recipient,
      type: 'tenancy_message',
      category: 'news',
      title: 'New message',
      body: '$senderName: ${_shorten(text)}',
      link: isTenant
          ? RouteNames.ownerTenancyMessages(tenancyId)
          : RouteNames.tenantTenancyMessages(tenancyId),
      houseId: tenancy.houseId,
      sourceId: tenancyId,
    );
  }

  static String _shorten(String text, {int max = 90}) {
    final clean = text.trim().replaceAll('\n', ' ');
    return clean.length <= max ? clean : '${clean.substring(0, max - 3)}...';
  }

  /// Owner approves an application: marks it approved, closes the tenant's other
  /// pending applications, creates the tenancy and marks the room occupied.
  Future<void> approveApplication({
    required Application application,
    required num monthlyRate,
    int dueDay = 5,
    num depositAmount = 0,
    DateTime? moveInDate,
  }) async {
    final a = application;
    final ownerId = await _ownerOf(a.houseId);
    await _ensureTenantFree(a.tenantId, ownerId);
    final roomRef = _roomRef(a.houseId, a.roomId);
    final room = await roomRef.get();
    if (!room.exists || Room.fromDoc(room).status != RoomStatus.vacant) {
      throw const AppException('This room is no longer available.');
    }

    final batch = _db.batch();
    final others = await _db
        .collection(FirestorePaths.applications)
        .where('tenantId', isEqualTo: a.tenantId)
        .where('ownerId', isEqualTo: ownerId)
        .where('status', isEqualTo: ApplicationStatus.applied.value)
        .get();
    for (final d in others.docs) {
      batch.update(d.reference, {
        'status':
            (d.id == a.id
                    ? ApplicationStatus.approved
                    : ApplicationStatus.closed)
                .value,
      });
    }

    final tenancy = Tenancy(
      id: FirestorePaths.tenancyId(a.tenantId, a.houseId),
      tenantId: a.tenantId,
      tenantName: a.tenantName,
      houseId: a.houseId,
      houseName: a.houseName,
      roomId: a.roomId,
      roomLabel: a.roomLabel,
      monthlyRate: monthlyRate,
      dueDay: dueDay,
      depositAmount: depositAmount,
      moveInDate: moveInDate ?? DateTime.now(),
    );
    batch.set(_col.doc(tenancy.id), {
      ...tenancy.toMap(),
      'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(roomRef, {'status': RoomStatus.occupied.value});
    await batch.commit();
    await InAppNotifier.send(
      _db,
      recipientId: a.tenantId,
      type: 'application_update',
      category: 'rent',
      title: 'Application approved',
      body:
          'You are now a tenant of ${a.roomLabel} at ${a.houseName}. '
          'Your rental details are ready.',
      link: RouteNames.tenantHome,
      houseId: a.houseId,
      sourceId: a.id,
    );
  }

  /// Adds a current tenant who has no Rentr account yet.
  /// TODO: invite code so they can link their account later.
  Future<String> addManualTenant({
    required String tenantName,
    required String houseId,
    required String houseName,
    required String roomId,
    required String roomLabel,
    required num monthlyRate,
    int dueDay = 5,
    num depositAmount = 0,
    DateTime? moveInDate,
  }) async {
    final room = await _roomRef(houseId, roomId).get();
    if (!room.exists || Room.fromDoc(room).status != RoomStatus.vacant) {
      throw const AppException('This room is no longer available.');
    }
    final tenantId = 'manual-${DateTime.now().microsecondsSinceEpoch}';
    final tenancy = Tenancy(
      id: FirestorePaths.tenancyId(tenantId, houseId),
      tenantId: tenantId,
      tenantName: tenantName,
      houseId: houseId,
      houseName: houseName,
      roomId: roomId,
      roomLabel: roomLabel,
      monthlyRate: monthlyRate,
      dueDay: dueDay,
      depositAmount: depositAmount,
      moveInDate: moveInDate ?? DateTime.now(),
    );
    final batch = _db.batch();
    batch.set(_col.doc(tenancy.id), {
      ...tenancy.toMap(),
      'ownerId': await _ownerOf(houseId),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(_roomRef(houseId, roomId), {
      'status': RoomStatus.occupied.value,
    });
    await batch.commit();
    return tenancy.id;
  }

  /// Ends the tenancy and frees the room.
  Future<void> end(Tenancy tenancy) async {
    final batch = _db.batch();
    batch.update(_col.doc(tenancy.id), {
      'status': TenancyStatus.ended.value,
      'endedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_roomRef(tenancy.houseId, tenancy.roomId), {
      'status': RoomStatus.vacant.value,
    });
    await batch.commit();
    await InAppNotifier.send(
      _db,
      recipientId: tenancy.tenantId,
      type: 'tenancy_update',
      category: 'rent',
      title: 'Tenancy ended',
      body:
          'Your tenancy at ${tenancy.houseName} (${tenancy.roomLabel}) '
          'has ended.',
      link: RouteNames.tenantHome,
      houseId: tenancy.houseId,
      sourceId: tenancy.id,
    );
  }

  Future<void> updateTerms(
    String tenancyId, {
    num? monthlyRate,
    int? dueDay,
    num? depositAmount,
  }) async {
    final data = <String, dynamic>{
      if (monthlyRate != null) 'monthlyRate': monthlyRate,
      if (dueDay != null) 'dueDay': dueDay,
      if (depositAmount != null) 'depositAmount': depositAmount,
    };
    if (data.isEmpty) return;
    await _col.doc(tenancyId).update(data);

    final snapshot = await _col.doc(tenancyId).get();
    if (!snapshot.exists) return;
    final tenancy = Tenancy.fromDoc(snapshot);
    await InAppNotifier.send(
      _db,
      recipientId: tenancy.tenantId,
      type: 'tenancy_update',
      category: 'rent',
      title: 'Rental terms updated',
      body:
          'The rent for ${tenancy.roomLabel} is now '
          '${tenancy.monthlyRate.peso} per month.',
      link: RouteNames.tenantHome,
      houseId: tenancy.houseId,
      sourceId: tenancyId,
    );
  }

  Future<void> _ensureTenantFree(String tenantId, String ownerId) async {
    final active = await _col
        .where('tenantId', isEqualTo: tenantId)
        .where('ownerId', isEqualTo: ownerId)
        .where('status', isEqualTo: TenancyStatus.active.value)
        .limit(1)
        .get();
    if (active.docs.isNotEmpty) {
      throw const AppException('This tenant already has an active tenancy.');
    }
  }
}
