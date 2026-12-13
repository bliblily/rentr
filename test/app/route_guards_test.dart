import 'package:flutter_test/flutter_test.dart';
import 'package:rentr/app/router/route_guards.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/providers/providers.dart';

void main() {
  String? go(AppDestination d, String location) =>
      RouteGuards.redirect(d, location);

  test('loading always shows splash', () {
    expect(go(AppDestination.loading, RouteNames.login), RouteNames.splash);
    expect(go(AppDestination.loading, RouteNames.splash), isNull);
  });

  test('signed out can only see public auth routes', () {
    expect(go(AppDestination.signedOut, RouteNames.splash), RouteNames.login);
    expect(
      go(AppDestination.signedOut, RouteNames.ownerHome),
      RouteNames.login,
    );
    expect(go(AppDestination.signedOut, RouteNames.register), isNull);
    expect(go(AppDestination.signedOut, RouteNames.forgotPassword), isNull);
  });

  test('new social user must pick a role', () {
    expect(
      go(AppDestination.needsProfile, RouteNames.login),
      RouteNames.roleSelection,
    );
    expect(go(AppDestination.needsProfile, RouteNames.roleSelection), isNull);
  });

  test('owner without a plan is held at the paywall', () {
    expect(
      go(AppDestination.ownerNeedsPlan, RouteNames.ownerHome),
      RouteNames.ownerPaywall,
    );
    expect(go(AppDestination.ownerNeedsPlan, RouteNames.ownerPaywall), isNull);
  });

  test(
    'owner with a plan can open the paywall to upgrade and use /owner sub-routes',
    () {
      expect(go(AppDestination.ownerHome, RouteNames.ownerPaywall), isNull);
      expect(go(AppDestination.ownerHome, '/owner/houses/1'), isNull);
      expect(
        go(AppDestination.ownerHome, RouteNames.guestHome),
        RouteNames.ownerHome,
      );
    },
  );

  test('guest and confirmed tenant stay in their own area', () {
    expect(
      go(AppDestination.tenantGuest, RouteNames.tenantHome),
      RouteNames.guestHome,
    );
    expect(
      go(AppDestination.tenantGuest, RouteNames.guestInquiry('house-1')),
      isNull,
    );
    expect(
      go(AppDestination.tenantHome, RouteNames.guestHome),
      RouteNames.tenantHome,
    );
    expect(go(AppDestination.tenantHome, '/tenant/payments'), isNull);
  });

  test('profile, settings and help are open to every signed-in user', () {
    for (final d in [
      AppDestination.ownerNeedsPlan,
      AppDestination.ownerHome,
      AppDestination.tenantGuest,
      AppDestination.tenantHome,
    ]) {
      expect(go(d, RouteNames.profile), isNull);
      expect(go(d, RouteNames.settings), isNull);
    }
    expect(go(AppDestination.signedOut, RouteNames.profile), RouteNames.login);
  });

  test('notifications stay reachable for every signed-in user', () {
    for (final d in [
      AppDestination.ownerNeedsPlan,
      AppDestination.ownerHome,
      AppDestination.tenantGuest,
      AppDestination.tenantHome,
      AppDestination.loading,
    ]) {
      expect(go(d, RouteNames.notifications), isNull, reason: '$d');
    }
    expect(
      go(AppDestination.signedOut, RouteNames.notifications),
      RouteNames.login,
    );
    expect(
      go(AppDestination.needsProfile, RouteNames.notifications),
      RouteNames.roleSelection,
    );
  });
}
