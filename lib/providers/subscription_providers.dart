import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

import 'auth_providers.dart';
import 'repository_providers.dart';
import 'session_providers.dart';

/// The signed-in owner's subscription. Null for tenants.
final subscriptionProvider = StreamProvider<Subscription?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null || ref.watch(currentRoleProvider) != UserRole.owner) return Stream.value(null);
  return ref.watch(subscriptionRepositoryProvider).watchSubscription(uid);
});

/// Max houses allowed by the active plan (0 without one).
final houseLimitProvider =
    Provider<int>((ref) => ref.watch(subscriptionProvider).valueOrNull?.houseLimit ?? 0);

final canAddHouseProvider = Provider<bool>((ref) {
  final count = ref.watch(ownerHousesProvider).valueOrNull?.length ?? 0;
  return count < ref.watch(houseLimitProvider);
});
