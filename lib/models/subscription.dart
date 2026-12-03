import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

/// An owner's subscription state. Document id = ownerId.
/// Choosing a plan in the app activates it immediately (paid outside the app).
class Subscription {
  const Subscription({
    required this.ownerId,
    this.planId,
    this.status = SubscriptionStatus.none,
    this.validUntil,
  });

  final String ownerId;
  final String? planId;
  final SubscriptionStatus status;
  final DateTime? validUntil;

  factory Subscription.none(String ownerId) => Subscription(ownerId: ownerId);

  SubscriptionPlan? get plan => SubscriptionPlan.byId(planId);

  bool get isActive =>
      status == SubscriptionStatus.active && (validUntil == null || validUntil!.isAfter(DateTime.now()));

  bool get isPending => status == SubscriptionStatus.pending;

  /// How many houses this owner may have (0 without an active plan).
  int get houseLimit => isActive ? (plan?.maxHouses ?? 0) : 0;

  factory Subscription.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return Subscription(
      ownerId: doc.id,
      planId: m['planId'] as String?,
      status: SubscriptionStatus.fromValue(m['status'] as String?),
      validUntil: FirestoreConverters.date(m['validUntil']),
    );
  }

  Map<String, dynamic> toMap() => {
        'planId': planId,
        'status': status.value,
        'validUntil': FirestoreConverters.timestamp(validUntil),
      };
}
