import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../boarding_houses/widgets/house_switcher.dart';
import '../providers/inquiry_providers.dart';

/// Inquiries from tenants about the selected house. Tap one to read and reply.
class OwnerInquiriesScreen extends ConsumerWidget {
  const OwnerInquiriesScreen({super.key});

  static String _preview(String s) =>
      s.length > 80 ? '${s.substring(0, 80)}...' : s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenForErrors(context, ref, ownerInquiryControllerProvider);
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
                ref
                    .watch(houseInquiriesProvider(house.id))
                    .when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(24),
                        child: LoadingView(),
                      ),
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
                                      leading: UserAvatar(
                                        name: i.tenantName,
                                        radius: 22,
                                      ),
                                      trailing: !i.isRead
                                          ? const StatusBadge(
                                              'New',
                                              tone: BadgeTone.danger,
                                            )
                                          : i.hasReply
                                          ? const StatusBadge(
                                              'Replied',
                                              tone: BadgeTone.success,
                                            )
                                          : null,
                                      onTap: () {
                                        if (!i.isRead) {
                                          ref
                                              .read(
                                                ownerInquiryControllerProvider
                                                    .notifier,
                                              )
                                              .markRead(i.id);
                                        }
                                        showInquiryChat(context, i);
                                      },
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
