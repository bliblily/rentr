import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

/// Owner subscription, paid for outside the app (no payment gateway).
/// Choosing a plan activates it immediately; the owner settles the payment
/// with Rentr directly.
class SubscriptionRepository {
  SubscriptionRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _subscriptionRef(String ownerId) =>
      _db.doc(FirestorePaths.subscription(ownerId));

  /// Emits [Subscription.none] when the owner has never subscribed.
  Stream<Subscription> watchSubscription(String ownerId) => _subscriptionRef(ownerId)
      .snapshots()
      .map((d) => d.exists ? Subscription.fromDoc(d) : Subscription.none(ownerId));

  /// Activates [plan] for [ownerId] right away. Subscribing while a plan is
  /// still active extends it by one month instead of restarting it from today.
  Future<void> activate(String ownerId, SubscriptionPlan plan) async {
    final ref = _subscriptionRef(ownerId);
    final current = await ref.get();
    final currentSub = current.exists ? Subscription.fromDoc(current) : null;
    final startsFrom = currentSub != null && currentSub.isActive && currentSub.validUntil != null
        ? currentSub.validUntil!
        : DateTime.now();

    await ref.set(
      {
        'planId': plan.id,
        'status': SubscriptionStatus.active.value,
        'validUntil': FirestoreConverters.timestamp(startsFrom.add(const Duration(days: 30))),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
