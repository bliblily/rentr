import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

import 'auth_providers.dart';
import 'repository_providers.dart';
import 'subscription_providers.dart';

// ---------------- owner session

final ownerHousesProvider = StreamProvider<List<BoardingHouse>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null || ref.watch(currentRoleProvider) != UserRole.owner) return Stream.value(const []);
  return ref.watch(houseRepositoryProvider).watchOwnerHouses(uid);
});

/// Which of the owner's houses the owner screens are showing.
final selectedHouseIdProvider = StateProvider<String?>((ref) => null);

/// The owner dismissed the plans screen with X to explore the app for now.
/// Reset on sign-out, so the plans screen shows again on the next visit.
final paywallDismissedProvider = StateProvider<bool>((ref) => false);

/// Selected house, falling back to the first one (e.g. after the selected one is deleted).
final selectedHouseProvider = Provider<BoardingHouse?>((ref) {
  final houses = ref.watch(ownerHousesProvider).valueOrNull ?? const <BoardingHouse>[];
  if (houses.isEmpty) return null;
  final id = ref.watch(selectedHouseIdProvider);
  return houses.firstWhere((h) => h.id == id, orElse: () => houses.first);
});

// ---------------- tenant session

/// The tenant's active tenancy. Null means guest (browse only).
final activeTenancyProvider = StreamProvider<Tenancy?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null || ref.watch(currentRoleProvider) != UserRole.tenant) return Stream.value(null);
  return ref.watch(tenancyRepositoryProvider).watchActiveForTenant(uid);
});

// ---------------- where the app should be

enum AppDestination { loading, signedOut, needsProfile, ownerNeedsPlan, ownerHome, tenantGuest, tenantHome }

/// Single source of truth for route guards (app/router/route_guards.dart).
final appDestinationProvider = Provider<AppDestination>((ref) {
  switch (ref.watch(authStatusProvider)) {
    case AuthStatus.loading:
      return AppDestination.loading;
    case AuthStatus.signedOut:
      return AppDestination.signedOut;
    case AuthStatus.needsProfile:
      return AppDestination.needsProfile;
    case AuthStatus.ready:
      break;
  }
  final user = ref.watch(appUserProvider).valueOrNull;
  if (user == null) return AppDestination.loading;

  if (user.isOwner) {
    final sub = ref.watch(subscriptionProvider);
    if (sub.isLoading) return AppDestination.loading;
    final active = sub.valueOrNull?.isActive ?? false;
    if (!active && !ref.watch(paywallDismissedProvider)) return AppDestination.ownerNeedsPlan;
    return AppDestination.ownerHome;
  }

  final tenancy = ref.watch(activeTenancyProvider);
  if (tenancy.isLoading) return AppDestination.loading;
  return tenancy.valueOrNull != null ? AppDestination.tenantHome : AppDestination.tenantGuest;
});
