import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/app/theme/theme.dart';

import '../controllers/auth_controller.dart';
import '../widgets/auth_form_header.dart';
import '../widgets/auth_scaffold.dart';

/// Shown to a signed-in user who has no profile yet (first social sign-in).
class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenForAuthErrors(context, ref);
    final loading = ref.watch(authControllerProvider).isLoading;
    final controller = ref.read(authControllerProvider.notifier);
    final email = ref.watch(authStateProvider).valueOrNull?.email;

    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthFormHeader(
            title: 'How will you use Rentr?',
            subtitle: email == null ? null : 'Signed in as $email',
          ),
          const SizedBox(height: 24),
          _RoleOption(
            icon: Icons.search_rounded,
            title: 'I am looking for a room',
            description: 'Browse boarding houses and manage your stay. Always free.',
            onTap: loading ? null : () => controller.completeProfile(UserRole.tenant),
          ),
          const SizedBox(height: 12),
          _RoleOption(
            icon: Icons.home_work_outlined,
            title: 'I manage boarding houses',
            description: 'Rooms, tenants and rent in one place. Subscription required.',
            onTap: loading ? null : () => controller.completeProfile(UserRole.owner),
          ),
          const SizedBox(height: 12),
          TextLinkButton(
            label: 'Use a different account',
            onPressed: loading ? null : controller.signOut,
          ),
        ],
      ),
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.neutralBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(icon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(description, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
