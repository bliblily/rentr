import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../boarding_houses/widgets/house_switcher.dart';
import '../providers/inquiry_providers.dart';

/// Inquiries from tenants about the selected house. Tap one to read and reply.
class OwnerInquiriesScreen extends ConsumerWidget {
  const OwnerInquiriesScreen({super.key});

  void _open(BuildContext context, Inquiry inquiry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (_) => _InquirySheet(inquiry: inquiry),
    );
  }

  static String _preview(String s) => s.length > 80 ? '${s.substring(0, 80)}...' : s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final house = ref.watch(selectedHouseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inquiries')),
      body: house == null
          ? const EmptyState(
              title: 'No boarding house yet',
              icon: Icons.question_answer_outlined,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
              children: [
                const HouseSwitcher(),
                const SizedBox(height: 16),
                ref.watch(houseInquiriesProvider(house.id)).when(
                      loading: () =>
                          const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
                      error: (e, _) => ErrorView(error: e),
                      data: (list) => list.isEmpty
                          ? const EmptyState(
                              title: 'No inquiries yet',
                              message: 'Questions from tenants show up here.',
                              icon: Icons.question_answer_outlined,
                            )
                          : Column(
                              children: [
                                for (final i in list)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: InfoListTile(
                                      title: i.tenantName,
                                      subtitle:
                                          '${i.roomLabel ?? 'General'} · ${_preview(i.message)}',
                                      leading: UserAvatar(name: i.tenantName, radius: 22),
                                      trailing: !i.isRead
                                          ? const StatusBadge('New', tone: BadgeTone.danger)
                                          : i.hasReply
                                              ? const StatusBadge('Replied',
                                                  tone: BadgeTone.success)
                                              : null,
                                      onTap: () => _open(context, i),
                                    ),
                                  ),
                              ],
                            ),
                    ),
              ],
            ),
    );
  }
}

class _InquirySheet extends ConsumerStatefulWidget {
  const _InquirySheet({required this.inquiry});

  final Inquiry inquiry;

  @override
  ConsumerState<_InquirySheet> createState() => _InquirySheetState();
}

class _InquirySheetState extends ConsumerState<_InquirySheet> {
  late final _reply = TextEditingController(text: widget.inquiry.reply);

  @override
  void initState() {
    super.initState();
    if (!widget.inquiry.isRead) {
      Future.microtask(
        () => ref.read(ownerInquiryControllerProvider.notifier).markRead(widget.inquiry.id),
      );
    }
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _reply.text.trim();
    if (text.isEmpty) {
      context.showError('Write a reply first.');
      return;
    }
    final controller = ref.read(ownerInquiryControllerProvider.notifier);
    final ok = await controller.reply(widget.inquiry.id, text);
    if (!mounted) return;
    if (ok) {
      context.showSuccess('Reply sent');
      Navigator.pop(context);
    } else {
      context.showError(controller.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.inquiry;
    final loading = ref.watch(ownerInquiryControllerProvider).isLoading;

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 22, 22 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(i.tenantName, style: AppTextStyles.screenTitle),
            Text(
              [
                i.roomLabel ?? 'General question',
                if (i.createdAt != null) i.createdAt!.shortDate,
              ].join(' · '),
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 12),
            AppCard(child: Text(i.message)),
            const SizedBox(height: 16),
            AppTextField(
              controller: _reply,
              label: i.hasReply ? 'Your reply (you can edit it)' : 'Your reply',
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Send reply', loading: loading, onPressed: _send),
          ],
        ),
      ),
    );
  }
}
