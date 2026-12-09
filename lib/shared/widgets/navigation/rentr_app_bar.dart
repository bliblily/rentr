import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'account_menu.dart';

/// App bar with the Rentr wordmark and the account (avatar) menu.
class RentrAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const RentrAppBar({
    super.key,
    this.actions = const [],
    this.showAccountMenu = true,
  });

  /// Shown before the avatar.
  final List<Widget> actions;

  /// Set to false on screens where the avatar menu should not appear
  /// (for example the paywall, which offers an X instead).
  final bool showAccountMenu;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(currentUserIdProvider) != null;
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final role = ref.watch(currentRoleProvider);
    final canMessage =
        role == UserRole.owner ||
        (role == UserRole.tenant &&
            ref.watch(activeTenancyProvider).valueOrNull != null);
    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/images/rentr_logo.svg',
            width: 25,
            height: 25,
          ),
          const SizedBox(width: 7),
          Text('Rentr', style: AppTextStyles.logo(size: 24)),
        ],
      ),
      actions: [
        ...actions,
        if (showAccountMenu && signedIn && canMessage)
          IconButton(
            tooltip: 'Messages',
            onPressed: () => context.push(
              role == UserRole.owner
                  ? RouteNames.ownerMessages
                  : RouteNames.tenantMessages,
            ),
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            color: AppColors.ink,
          ),
        if (showAccountMenu && signedIn)
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push(RouteNames.notifications),
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        if (showAccountMenu) const AccountMenu(),
        const SizedBox(width: 8),
      ],
    );
  }
}
