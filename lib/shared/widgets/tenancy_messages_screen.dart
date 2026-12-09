import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/widgets/feedback/empty_state.dart';
import 'package:rentr/shared/widgets/feedback/error_view.dart';
import 'package:rentr/shared/widgets/feedback/loading_view.dart';

class TenantMessagesScreen extends ConsumerWidget {
  const TenantMessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenancy = ref.watch(activeTenancyProvider);
    return tenancy.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, _) => Scaffold(body: ErrorView(error: error)),
      data: (active) => active == null
          ? Scaffold(
              appBar: AppBar(title: const Text('Messages')),
              body: const EmptyState(
                title: 'No active tenancy',
                message: 'Messaging is available after your application is confirmed.',
              ),
            )
          : TenancyMessagesScreen(tenancyId: active.id),
    );
  }
}

class TenancyMessagesScreen extends ConsumerStatefulWidget {
  const TenancyMessagesScreen({super.key, required this.tenancyId});

  final String tenancyId;

  @override
  ConsumerState<TenancyMessagesScreen> createState() =>
      _TenancyMessagesScreenState();
}

class _TenancyMessagesScreenState
    extends ConsumerState<TenancyMessagesScreen> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.isEmpty) return;
    final sent = await ref
        .read(tenancyMessageControllerProvider.notifier)
        .send(widget.tenancyId, text);
    if (sent && mounted) _message.clear();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, tenancyMessageControllerProvider);
    final tenancy = ref.watch(messagingTenancyProvider(widget.tenancyId));
    final userId = ref.watch(currentUserIdProvider);
    final isOwner = ref.watch(currentRoleProvider) == UserRole.owner;

    return tenancy.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: error),
      ),
      data: (item) {
        if (item == null ||
            !item.isActive ||
            (userId != item.ownerId && userId != item.tenantId)) {
          return Scaffold(
            appBar: AppBar(title: const Text('Messages')),
            body: const EmptyState(
              title: 'Conversation unavailable',
              message: 'This conversation is only available to the active tenant and owner.',
            ),
          );
        }

        final messages = ref.watch(tenancyMessagesProvider(item.id));
        final sending =
            ref.watch(tenancyMessageControllerProvider).isLoading;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isOwner ? item.tenantName : item.houseName),
                Text(
                  '${item.houseName} · ${item.roomLabel}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: messages.when(
                  loading: () => const LoadingView(),
                  error: (error, _) => ErrorView(error: error),
                  data: (items) => items.isEmpty
                      ? const EmptyState(
                          title: 'Start a conversation',
                          message: 'Send a message to the owner or tenant.',
                          icon: Icons.chat_bubble_outline_rounded,
                        )
                      : ListView(
                          reverse: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          children: [
                            for (final message in items.reversed)
                              _MessageBubble(
                                message: message,
                                mine: message.senderId == userId,
                              ),
                          ],
                        ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  10,
                  8,
                  10 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _message,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 1000,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Message',
                          counterText: '',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filled(
                      onPressed: sending ? null : _send,
                      tooltip: 'Send message',
                      icon: sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.mine});

  final TenancyMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final background = mine ? AppColors.ink : AppColors.neutralBg;
    final foreground = mine ? Colors.white : AppColors.ink;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!mine)
                Text(
                  message.senderName,
                  style: TextStyle(
                    color: foreground.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              Text(message.text, style: TextStyle(color: foreground)),
              if (message.createdAt != null)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    message.createdAt!.shortDate,
                    style: TextStyle(
                      color: foreground.withValues(alpha: 0.65),
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
