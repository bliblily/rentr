import 'package:rentr/providers/providers.dart';

import 'route_names.dart';

/// Decides where the app should be for the current [AppDestination].
/// Returns null when the user is already in an allowed place.
abstract final class RouteGuards {
  static const _publicRoutes = {
    RouteNames.login,
    RouteNames.register,
    RouteNames.forgotPassword,
  };

  static const _sharedRoutes = {
    RouteNames.profile,
    RouteNames.settings,
    RouteNames.help,
    RouteNames.notifications,
  };

  static String? redirect(AppDestination destination, String location) {
    // Shared screens stay reachable while the session is settling, so a tap on
    // notifications (for example) is not bounced to the splash screen.
    final blockedBySession =
        destination == AppDestination.signedOut ||
        destination == AppDestination.needsProfile;
    if (_sharedRoutes.contains(location) && !blockedBySession) return null;

    switch (destination) {
      case AppDestination.loading:
        return location == RouteNames.splash ? null : RouteNames.splash;

      case AppDestination.signedOut:
        return _publicRoutes.contains(location) ? null : RouteNames.login;

      case AppDestination.needsProfile:
        return location == RouteNames.roleSelection
            ? null
            : RouteNames.roleSelection;

      case AppDestination.ownerNeedsPlan:
        return location.startsWith(RouteNames.ownerPaywall)
            ? null
            : RouteNames.ownerPaywall;

      case AppDestination.ownerHome:
        // Owners may open the plans screen at any time (e.g. to upgrade).
        return location.startsWith(RouteNames.ownerHome)
            ? null
            : RouteNames.ownerHome;

      case AppDestination.tenantGuest:
        return location.startsWith(RouteNames.guestHome)
            ? null
            : RouteNames.guestHome;

      case AppDestination.tenantHome:
        return location.startsWith(RouteNames.tenantHome)
            ? null
            : RouteNames.tenantHome;
    }
  }
}
