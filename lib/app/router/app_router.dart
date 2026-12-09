import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/auth/auth.dart';
import 'package:rentr/features/owner/owner.dart';
import 'package:rentr/features/tenant/tenant.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import 'route_guards.dart';
import 'route_names.dart';

/// All routes. Redirects come from [RouteGuards] and re-run whenever
/// [appDestinationProvider] changes (login, logout, plan activated, tenant confirmed).
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AppDestination>(
    appDestinationProvider,
    (_, __) => refresh.value++,
  );

  final router = GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: refresh,
    redirect: (context, state) => RouteGuards.redirect(
      ref.read(appDestinationProvider),
      state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(path: RouteNames.login, builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: RouteNames.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RouteNames.roleSelection,
        builder: (_, __) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: RouteNames.ownerPaywall,
        builder: (_, __) => const OwnerSubscriptionScreen(),
      ),
      GoRoute(
        path: RouteNames.ownerHome,
        builder: (_, __) => const OwnerShell(),
      ),
      GoRoute(
        path: RouteNames.ownerMessages,
        builder: (_, __) => const MessagesInboxScreen(),
      ),
      GoRoute(
        path: RouteNames.ownerMessagesPattern,
        builder: (_, state) => TenancyMessagesScreen(
          tenancyId: state.pathParameters['tenancyId']!,
        ),
      ),
      // 'new' must come before the :houseId pattern
      GoRoute(
        path: RouteNames.ownerHouseNew,
        builder: (_, __) => const HouseFormScreen(),
      ),
      GoRoute(
        path: RouteNames.ownerHousePattern,
        builder: (_, state) =>
            HouseDetailScreen(houseId: state.pathParameters['houseId']!),
      ),
      GoRoute(
        path: RouteNames.ownerHouseEditPattern,
        builder: (_, state) =>
            HouseFormScreen(houseId: state.pathParameters['houseId']),
      ),
      GoRoute(
        path: RouteNames.ownerRoomNewPattern,
        builder: (_, state) =>
            RoomFormScreen(houseId: state.pathParameters['houseId']!),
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
        builder: (_, state) => OwnerTenantDetailScreen(
          tenancyId: state.pathParameters['tenancyId']!,
        ),
      ),
      GoRoute(
        path: RouteNames.ownerRecordPaymentPattern,
        builder: (_, state) => RecordPaymentScreen(
          tenancyId: state.pathParameters['tenancyId']!,
          month: state.pathParameters['month']!,
        ),
      ),
      GoRoute(
        path: RouteNames.ownerUpdateDuesPattern,
        builder: (_, state) => UpdateDuesScreen(
          tenancyId: state.pathParameters['tenancyId']!,
          month: state.pathParameters['month']!,
        ),
      ),
      GoRoute(
        path: RouteNames.ownerPaymentHistoryPattern,
        builder: (_, state) => OwnerPaymentHistoryScreen(
          houseId: state.pathParameters['houseId']!,
        ),
      ),
      GoRoute(
        path: RouteNames.ownerMaintenance,
        builder: (_, __) => const OwnerMaintenanceListScreen(),
      ),
      GoRoute(
        path: RouteNames.ownerMaintenanceDetailPattern,
        builder: (_, state) => OwnerMaintenanceDetailScreen(
          requestId: state.pathParameters['requestId']!,
        ),
      ),
      GoRoute(
        path: RouteNames.ownerAnnouncements,
        builder: (_, __) => const OwnerAnnouncementsScreen(),
      ),
      GoRoute(
        path: RouteNames.ownerAnnouncementNew,
        builder: (_, __) => const CreateAnnouncementScreen(),
      ),
      GoRoute(
        path: RouteNames.tenantRequestNew,
        builder: (_, __) => const SubmitRequestScreen(),
      ),
      GoRoute(
        path: RouteNames.guestHome,
        builder: (_, __) => const GuestShell(),
      ),
      GoRoute(
        path: RouteNames.guestInquiryPattern,
        builder: (_, state) => SendInquiryScreen(
          houseId: state.pathParameters['houseId']!,
          roomId: state.uri.queryParameters['room'],
        ),
      ),
      GoRoute(
        path: RouteNames.guestHousePattern,
        builder: (_, state) =>
            TenantHouseDetailsScreen(houseId: state.pathParameters['houseId']!),
      ),
      GoRoute(
        path: RouteNames.guestRoomPattern,
        builder: (_, state) => TenantRoomDetailsScreen(
          houseId: state.pathParameters['houseId']!,
          roomId: state.pathParameters['roomId']!,
        ),
      ),
      GoRoute(
        path: RouteNames.tenantHome,
        builder: (_, __) => const TenantShell(),
      ),
      GoRoute(
        path: RouteNames.tenantMessages,
        builder: (_, __) => const TenantMessagesScreen(),
      ),
      GoRoute(
        path: RouteNames.tenantMessagesPattern,
        builder: (_, state) => TenancyMessagesScreen(
          tenancyId: state.pathParameters['tenancyId']!,
        ),
      ),
      GoRoute(
        path: RouteNames.tenantPayments,
        builder: (_, __) => const TenantPaymentsScreen(),
      ),
      GoRoute(
        path: RouteNames.tenantRequests,
        builder: (_, __) => const MyRequestsScreen(),
      ),
      GoRoute(
        path: RouteNames.tenantAnnouncements,
        builder: (_, __) => const TenantAnnouncementsScreen(),
      ),
      GoRoute(
        path: RouteNames.tenantApplications,
        builder: (_, __) => const MyApplicationsScreen(),
      ),
      GoRoute(
        path: RouteNames.profile,
        builder: (_, __) => const ProfileScreen(),
      ),
      GoRoute(
        path: RouteNames.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.help,
        builder: (_, __) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: RouteNames.notifications,
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: RouteNames.ownerInquiries,
        builder: (_, __) => const OwnerInquiriesScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
