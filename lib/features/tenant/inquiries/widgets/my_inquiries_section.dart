import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/inquiry_providers.dart';

/// "My inquiries" list with the owner's replies. Hidden when there are none.
class MyInquiriesSection extends ConsumerWidget {
  const MyInquiriesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inquiries = ref.watch(myInquiriesProvider).valueOrNull ?? const [];
    if (inquiries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'My inquiries'),
          for (final i in inquiries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            i.roomLabel == null ? i.houseName : '${i.houseName} · ${i.roomLabel}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        i.hasReply
                            ? const StatusBadge('Replied', tone: BadgeTone.success)
                            : const StatusBadge('Waiting for reply'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(i.message),
                    if (i.createdAt != null)
                      Text(i.createdAt!.shortDate, style: AppTextStyles.caption),
                    if (i.hasReply) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.neutralBg,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Owner replied',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                            ),
                            const SizedBox(height: 2),
                            Text(i.reply!),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
