import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../boarding_houses/widgets/house_menu.dart';
import '../../boarding_houses/widgets/house_switcher.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../inquiries/providers/inquiry_providers.dart';

/// Owner More tab: messages, maintenance, announcements and inquiries.
class OwnerMoreScreen extends ConsumerWidget {
  const OwnerMoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final house = ref.watch(selectedHouseProvider);
    final openCount = house == null
        ? 0
        : (ref.watch(houseRequestsProvider(house.id)).valueOrNull ?? const [])
              .where((r) => r.isOpen)
              .length;
    final unread = house == null
        ? 0
        : (ref.watch(houseInquiriesProvider(house.id)).valueOrNull ?? const [])
              .where((i) => !i.isRead)
              .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Text('More', style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
        if (house != null) ...[
          const SizedBox(height: 12),
          const HouseSwitcher(),
        ],
        const SizedBox(height: 16),
        if (house == null)
          EmptyState(
            title: 'No boarding house yet',
            message:
                'Add a boarding house to manage maintenance, announcements and inquiries.',
            icon: Icons.more_horiz_rounded,
            actionLabel: 'Add boarding house',
            onAction: () => openAddHouse(context, ref),
          )
        else ...[
          InfoListTile(
            title: 'Maintenance',
            subtitle: openCount > 0 ? '$openCount open' : 'No open requests',
            leadingIcon: Icons.build_outlined,
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(RouteNames.ownerMaintenance),
          ),
          const SizedBox(height: 10),
          InfoListTile(
            title: 'Announcements',
            subtitle: 'Post news to your tenants',
            leadingIcon: Icons.campaign_outlined,
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(RouteNames.ownerAnnouncements),
          ),
          const SizedBox(height: 10),
          InfoListTile(
            title: 'Messages',
            subtitle: 'Chat with your tenants',
            leadingIcon: Icons.chat_bubble_outline_rounded,
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(RouteNames.ownerMessages),
          ),
          const SizedBox(height: 10),
          InfoListTile(
            title: 'Inquiries',
            subtitle: unread > 0 ? '$unread new' : 'No new inquiries',
            leadingIcon: Icons.question_answer_outlined,
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(RouteNames.ownerInquiries),
          ),
        ],
      ],
    );
  }
}
