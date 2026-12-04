import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/announcement_providers.dart';

/// Tenant News tab: announcements from my boarding house.
class TenantAnnouncementsScreen extends ConsumerWidget {
  const TenantAnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcements = ref.watch(myAnnouncementsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Text('Announcements', style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
        const SizedBox(height: 16),
        announcements.when(
          loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
          error: (e, _) => ErrorView(error: e),
          data: (list) => list.isEmpty
              ? const EmptyState(
                  title: 'No announcements yet',
                  message: 'News from your boarding house shows up here.',
                  icon: Icons.campaign_outlined,
                )
              : Column(
                  children: [
                    for (final a in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AnnouncementCard(announcement: a),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
