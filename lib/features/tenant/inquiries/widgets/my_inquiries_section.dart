import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/inquiry_providers.dart';

/// Tenant conversations with owners. Hidden when there are no inquiries.
class MyInquiriesSection extends ConsumerWidget {
  const MyInquiriesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(myInquiriesProvider)
        .when(
          loading: () => const SizedBox.shrink(),
          error: (error, _) => Padding(
            padding: const EdgeInsets.only(top: 24),
            child: ErrorView(error: error),
          ),
          data: (inquiries) {
            if (inquiries.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'My conversations'),
                  for (final inquiry in inquiries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InfoListTile(
                        title: inquiry.roomLabel == null
                            ? inquiry.houseName
                            : '${inquiry.houseName} · ${inquiry.roomLabel}',
                        subtitle: inquiry.hasReply
                            ? 'Owner replied · Tap to continue chatting'
                            : 'Tap to open conversation',
                        leadingIcon: Icons.chat_bubble_outline_rounded,
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => showInquiryChat(context, inquiry),
                      ),
                    ),
                ],
              ),
            );
          },
        );
  }
}
