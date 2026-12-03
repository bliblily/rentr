import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';
import 'account_menu.dart';

/// App bar with the Rentr wordmark and the account (avatar) menu.
class RentrAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RentrAppBar({super.key, this.actions = const [], this.showAccountMenu = true});

  /// Shown before the avatar.
  final List<Widget> actions;

  /// Set to false on screens where the avatar menu should not appear
  /// (for example the paywall, which offers an X instead).
  final bool showAccountMenu;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      title: Text('Rentr', style: AppTextStyles.logo(size: 24)),
      actions: [
        ...actions,
        if (showAccountMenu) const AccountMenu(),
        const SizedBox(width: 8),
      ],
    );
  }
}
