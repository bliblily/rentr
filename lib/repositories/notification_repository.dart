import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class NotificationRepository {
  NotificationRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _items(String userId) =>
      _db.collection(FirestorePaths.notificationItems(userId));

  Stream<List<AppNotification>> watchForUser(String userId) => _items(userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(AppNotification.fromDoc).toList());

  Future<void> markRead(String userId, String notificationId) =>
      _items(userId).doc(notificationId).update({'read': true});

  Future<void> markAllRead(String userId, List<String> notificationIds) async {
    for (var start = 0; start < notificationIds.length; start += 450) {
      final batch = _db.batch();
      final end = (start + 450).clamp(0, notificationIds.length);
      for (final id in notificationIds.sublist(start, end)) {
        batch.update(_items(userId).doc(id), {'read': true});
      }
      await batch.commit();
    }
  }
}
