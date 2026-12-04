import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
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
            context.push(RouteNames.profile);
          case AvatarMenuAction.settings:
            context.push(RouteNames.settings);
          case AvatarMenuAction.help:
            context.push(RouteNames.help);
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
