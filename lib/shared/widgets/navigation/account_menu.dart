import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/auth/controllers/auth_controller.dart';
import 'package:rentr/providers/providers.dart';

import '../feedback/confirm_dialog.dart';
import 'avatar_menu_button.dart';

/// The avatar menu wired to the signed-in user and the log-out action.
class AccountMenu extends ConsumerWidget {
  const AccountMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appUserProvider).valueOrNull;
    if (user == null) return const SizedBox.shrink();

    return AvatarMenuButton(
      name: user.name,
      email: user.email,
      photoUrl: user.photoUrl,
      onSelected: (action) async {
        switch (action) {
          case AvatarMenuAction.profile:
          case AvatarMenuAction.settings:
          case AvatarMenuAction.help:
            // TODO phase 7: open shared/screens (profile, settings, help)
            context.showSuccess('Coming soon');
          case AvatarMenuAction.logout:
            final confirmed = await ConfirmDialog.show(
              context,
              title: 'Log out?',
              confirmLabel: 'Log out',
              destructive: true,
            );
            if (confirmed) await ref.read(authControllerProvider.notifier).signOut();
        }
      },
    );
  }
}
