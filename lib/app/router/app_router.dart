import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/auth/auth.dart';
import 'package:rentr/features/owner/owner.dart';
import 'package:rentr/features/tenant/tenant.dart';
import 'package:rentr/providers/providers.dart';

import 'route_guards.dart';
import 'route_names.dart';

/// All routes. Redirects come from [RouteGuards] and re-run whenever
/// [appDestinationProvider] changes (login, logout, plan activated, tenant confirmed).
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AppDestination>(appDestinationProvider, (_, __) => refresh.value++);

  final router = GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: refresh,
    redirect: (context, state) =>
        RouteGuards.redirect(ref.read(appDestinationProvider), state.matchedLocation),
    routes: [
      GoRoute(path: RouteNames.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: RouteNames.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: RouteNames.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: RouteNames.forgotPassword, builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: RouteNames.roleSelection, builder: (_, __) => const RoleSelectionScreen()),
      GoRoute(path: RouteNames.ownerPaywall, builder: (_, __) => const OwnerSubscriptionScreen()),
      GoRoute(path: RouteNames.ownerHome, builder: (_, __) => const OwnerShell()),
      // GoRoute(
      //   path: RouteNames.ownerSubmitPayment,
      //   builder: (_, state) => SubmitSubscriptionPaymentScreen(planId: state.uri.queryParameters['plan']),
      // ),
      // 'new' must come before the :houseId pattern
      GoRoute(path: RouteNames.ownerHouseNew, builder: (_, __) => const HouseFormScreen()),
      GoRoute(
        path: RouteNames.ownerHousePattern,
        builder: (_, state) => HouseDetailScreen(houseId: state.pathParameters['houseId']!),
      ),
      GoRoute(
        path: RouteNames.ownerHouseEditPattern,
        builder: (_, state) => HouseFormScreen(houseId: state.pathParameters['houseId']),
      ),
      GoRoute(
        path: RouteNames.ownerRoomNewPattern,
        builder: (_, state) => RoomFormScreen(houseId: state.pathParameters['houseId']!),
      ),
      GoRoute(
        path: RouteNames.ownerRoomEditPattern,
        builder: (_, state) => RoomFormScreen(
          houseId: state.pathParameters['houseId']!,
          roomId: state.pathParameters['roomId'],
        ),
      ),
            GoRoute(
        path: RouteNames.ownerTenantAddPattern,
        builder: (_, state) =>
            AddExistingTenantScreen(houseId: state.pathParameters['houseId']!),
      ),
      GoRoute(
        path: RouteNames.ownerTenantPattern,
        builder: (_, state) =>
            OwnerTenantDetailScreen(tenancyId: state.pathParameters['tenancyId']!),
      ),
      GoRoute(path: RouteNames.guestHome, builder: (_, __) => const GuestShell()),
      GoRoute(path: RouteNames.guestHousePattern, builder: (_, state) =>
            TenantHouseDetailsScreen(houseId: state.pathParameters['houseId']!),),
      GoRoute(path: RouteNames.guestRoomPattern,builder: (_, state) => TenantRoomDetailsScreen(
          houseId: state.pathParameters['houseId']!,
          roomId: state.pathParameters['roomId']!),),
      GoRoute(path: RouteNames.tenantHome, builder: (_, __) => const TenantShell()),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
