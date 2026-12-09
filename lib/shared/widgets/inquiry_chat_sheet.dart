import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

/// Opens the live conversation for an inquiry.
Future<void> showInquiryChat(BuildContext context, Inquiry inquiry) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (_) => InquiryChatSheet(inquiry: inquiry),
    );

class InquiryChatSheet extends ConsumerStatefulWidget {
  const InquiryChatSheet({super.key, required this.inquiry});

  final Inquiry inquiry;

  @override
  ConsumerState<InquiryChatSheet> createState() => _InquiryChatSheetState();
}

class _InquiryChatSheetState extends ConsumerState<InquiryChatSheet> {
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
        .read(inquiryChatControllerProvider.notifier)
        .send(widget.inquiry.id, text);
    if (sent && mounted) _message.clear();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, inquiryChatControllerProvider);
    final userId = ref.watch(currentUserIdProvider);
    final isOwner = ref.watch(currentRoleProvider) == UserRole.owner;
    final sending = ref.watch(inquiryChatControllerProvider).isLoading;
    final inquiry = widget.inquiry;
    final messages = ref.watch(inquiryMessagesProvider(inquiry.id));

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
              child: Column(
                children: [
                  Text(
                    isOwner ? inquiry.tenantName : inquiry.houseName,
                    style: AppTextStyles.screenTitle,
                  ),
                  Text(
                    inquiry.roomLabel ?? 'House inquiry',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: messages.when(
                loading: () => const LoadingView(),
                error: (error, _) => ErrorView(error: error),
                data: (items) {
                  return ListView(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    children: [
                      for (final item in items.reversed)
                        _ChatBubble(
                          text: item.text,
                          senderName: item.senderName,
                          createdAt: item.createdAt,
                          mine: item.senderId == userId,
                        ),
                      if (inquiry.hasReply)
                        _ChatBubble(
                          text: inquiry.reply!,
                          senderName: isOwner ? 'You' : 'Owner',
                          createdAt: inquiry.repliedAt,
                          mine: isOwner,
                        ),
                      _ChatBubble(
                        text: inquiry.message,
                        senderName: inquiry.tenantName,
                        createdAt: inquiry.createdAt,
                        mine: !isOwner,
                      ),
                    ],
                  );
                },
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
                    icon: sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    tooltip: 'Send message',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.text,
    required this.senderName,
    required this.createdAt,
    required this.mine,
  });

  final String text;
  final String senderName;
  final DateTime? createdAt;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final color = mine ? AppColors.ink : AppColors.neutralBg;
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
            color: color,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!mine)
                Text(
                  senderName,
                  style: TextStyle(
                    color: foreground.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              Text(text, style: TextStyle(color: foreground)),
              if (createdAt != null)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    createdAt!.shortDate,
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
