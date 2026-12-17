import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class TenancyRepository {
  TenancyRepository(this._db);

  final FirebaseFirestore _db;

  /// Tenancy doc ids whose active-tenancy pointer was already written this
  /// session (see [_ensureActiveTenancyPointer]).
  final _pointersEnsured = <String>{};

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

  DocumentReference<Map<String, dynamic>> _manualTenantClaimRef(String email) =>
      _db
          .collection(FirestorePaths.manualTenantClaims)
          .doc(email.trim().toLowerCase());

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
      .map((s) {
        final tenancy = s.docs.isEmpty ? null : Tenancy.fromDoc(s.docs.first);
        if (tenancy != null) {
          unawaited(_ensureActiveTenancyPointer(tenancy));
        }
        return tenancy;
      });

  /// Manual tenancies keep their `manual-...` doc id after the tenant claims
  /// them, so security rules cannot find them at the deterministic
  /// `<tenantId>_<houseId>` path that `isActiveTenant` checks. Writes a
  /// `users/{uid}/activeTenancies/{houseId}` pointer to the real doc (the
  /// rules verify it against the tenancy), once per tenancy per session.
  /// Failures are swallowed so this stays harmless until the rules deploy.
  Future<void> _ensureActiveTenancyPointer(Tenancy tenancy) async {
    final expectedId = FirestorePaths.tenancyId(
      tenancy.tenantId,
      tenancy.houseId,
    );
    if (tenancy.id == expectedId || !_pointersEnsured.add(tenancy.id)) return;
    try {
      await _db
          .collection(FirestorePaths.users)
          .doc(tenancy.tenantId)
          .collection(FirestorePaths.activeTenancies)
          .doc(tenancy.houseId)
          .set({'tenancyId': tenancy.id, 'houseId': tenancy.houseId});
    } catch (_) {
      _pointersEnsured.remove(tenancy.id);
    }
  }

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

  /// Adds a current tenant who can later claim the tenancy with a verified email.
  Future<String> addManualTenant({
    required String tenantName,
    required String tenantEmail,
    required String houseId,
    required String houseName,
    required String roomId,
    required String roomLabel,
    required num monthlyRate,
    int dueDay = 5,
    num depositAmount = 0,
    DateTime? moveInDate,
  }) async {
    final normalizedEmail = tenantEmail.trim().toLowerCase();
    final ownerId = await _ownerOf(houseId);
    final roomRef = _roomRef(houseId, roomId);
    final claimRef = _manualTenantClaimRef(normalizedEmail);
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
      tenantEmail: normalizedEmail,
      isManual: true,
      dueDay: dueDay,
      depositAmount: depositAmount,
      moveInDate: moveInDate ?? DateTime.now(),
    );
    await _db.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomRef);
      if (!roomSnapshot.exists ||
          Room.fromDoc(roomSnapshot).status != RoomStatus.vacant) {
        throw const AppException('This room is no longer available.');
      }

      transaction.set(_col.doc(tenancy.id), {
        ...tenancy.toMap(),
        'ownerId': ownerId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      transaction.update(roomRef, {'status': RoomStatus.occupied.value});
      transaction.set(claimRef, {
        'tenantEmail': normalizedEmail,
        'tenancyId': tenancy.id,
        'houseId': houseId,
        'ownerId': ownerId,
      });
    });
    return tenancy.id;
  }

  /// Links a verified email account to its matching active manual tenancy.
  Future<bool> claimManualTenant({
    required String uid,
    required String tenantName,
    required String tenantEmail,
  }) async {
    final normalizedEmail = tenantEmail.trim().toLowerCase();
    final existing = await _col
        .where('tenantId', isEqualTo: uid)
        .where('status', isEqualTo: TenancyStatus.active.value)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw const AppException('This account already has an active rental.');
    }

    final claimRef = _manualTenantClaimRef(normalizedEmail);
    String claimedHouseId = '';
    String claimedHouseName = '';
    String claimedRoomLabel = '';
    final linked = await _db.runTransaction((transaction) async {
      final claimSnapshot = await transaction.get(claimRef);
      if (!claimSnapshot.exists) return false;
      final claim = claimSnapshot.data();
      if (claim == null || claim['tenantEmail'] != normalizedEmail) {
        throw const AppException('No active rental matches this email.');
      }

      final tenancyRef = _col.doc(
        FirestoreConverters.string(claim['tenancyId']),
      );
      final snapshot = await transaction.get(tenancyRef);
      final data = snapshot.data();
      if (!snapshot.exists ||
          data == null ||
          data['isManual'] != true ||
          data['status'] != TenancyStatus.active.value ||
          data['tenantEmail'] != normalizedEmail ||
          !FirestoreConverters.string(data['tenantId']).startsWith('manual-')) {
        throw const AppException(
          'This rental is no longer available to claim.',
        );
      }
      claimedHouseId = FirestoreConverters.string(data['houseId']);
      claimedHouseName = FirestoreConverters.string(data['houseName']);
      claimedRoomLabel = FirestoreConverters.string(data['roomLabel']);

      transaction.update(tenancyRef, {
        'tenantId': uid,
        'tenantName': tenantName,
        'claimedAt': FieldValue.serverTimestamp(),
      });
      transaction.delete(claimRef);
      return true;
    });
    if (linked) {
      await InAppNotifier.send(
        _db,
        recipientId: uid,
        type: 'tenancy_update',
        category: 'rent',
        title: 'Rental linked',
        body:
            'Your rental at $claimedHouseName ($claimedRoomLabel) '
            'is now linked to this account.',
        link: RouteNames.tenantHome,
        houseId: claimedHouseId,
      );
    }
    return linked;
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
    if (tenancy.isManual &&
        tenancy.tenantId.startsWith('manual-') &&
        tenancy.tenantEmail.isNotEmpty) {
      batch.delete(_manualTenantClaimRef(tenancy.tenantEmail));
    }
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
