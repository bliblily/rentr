import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/widgets/cards/app_card.dart';
import 'package:rentr/shared/widgets/feedback/empty_state.dart';
import 'package:rentr/shared/widgets/feedback/error_view.dart';
import 'package:rentr/shared/widgets/feedback/loading_view.dart';
import 'package:rentr/shared/widgets/navigation/avatar_menu_button.dart';

class MessagesInboxScreen extends ConsumerWidget {
  const MessagesInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenancies = ref.watch(ownerActiveTenanciesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: tenancies.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(error: error),
        data: (items) => items.isEmpty
            ? const EmptyState(
                title: 'No confirmed tenants',
                message:
                    'Conversations with confirmed tenants will appear here.',
                icon: Icons.chat_bubble_outline_rounded,
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) =>
                    _ConversationTile(tenancy: items[index]),
              ),
      ),
    );
  }
}

class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({required this.tenancy});

  final Tenancy tenancy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = ref
        .watch(latestTenancyMessageProvider(tenancy.id))
        .valueOrNull;
    final currentUid = ref.watch(currentUserIdProvider);
    final preview = latest == null
        ? null
        : latest.senderId == currentUid
        ? 'You: ${latest.text}'
        : latest.text;

    return AppCard(
      onTap: () => context.push(RouteNames.ownerTenancyMessages(tenancy.id)),
      child: Row(
        children: [
          UserAvatar(name: tenancy.tenantName, radius: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tenancy.tenantName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  '${tenancy.houseName} · ${tenancy.roomLabel}',
                  style: AppTextStyles.caption,
                ),
                if (preview != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.neutral,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
