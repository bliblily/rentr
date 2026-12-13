import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../constants/firestore_paths.dart';

/// Writes in-app notifications from the app itself.
///
/// Cloud Functions are the original producer, but they need the Blaze plan.
/// These client-side writes keep the inbox useful on the Spark plan. Failures
/// are swallowed so they never block the action the user actually performed.
abstract final class InAppNotifier {
  static String? get _senderId => FirebaseAuth.instance.currentUser?.uid;

  static Future<void> send(
    FirebaseFirestore db, {
    required String recipientId,
    required String type,
    required String category,
    required String title,
    required String body,
    String? link,
    String? houseId,
    String? sourceId,
  }) async {
    final senderId = _senderId;
    if (senderId == null ||
        recipientId.isEmpty ||
        recipientId.startsWith('manual-')) {
      return;
    }

    try {
      await db
          .collection(FirestorePaths.notifications)
          .doc(recipientId)
          .collection('items')
          .add({
            'title': title,
            'body': body,
            'type': type,
            'category': category,
            if (link != null) 'link': link,
            'senderId': senderId,
            'read': false,
            'createdAt': FieldValue.serverTimestamp(),
            if (houseId != null) 'houseId': houseId,
            if (sourceId != null) 'sourceId': sourceId,
          });
    } catch (error) {
      debugPrint('Could not create notification: $error');
    }
  }

  static Future<void> sendMany(
    FirebaseFirestore db, {
    required Iterable<String> recipientIds,
    required String type,
    required String category,
    required String title,
    required String body,
    String? link,
    String? houseId,
    String? sourceId,
  }) async {
    final unique = recipientIds.toSet();
    await Future.wait(
      unique.map(
        (id) => send(
          db,
          recipientId: id,
          type: type,
          category: category,
          title: title,
          body: body,
          link: link,
          houseId: houseId,
          sourceId: sourceId,
        ),
      ),
    );
  }
}
