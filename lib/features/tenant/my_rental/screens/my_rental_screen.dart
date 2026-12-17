import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/rental_providers.dart';

/// Tenant Rental tab: house, room, rent terms and house info.
class MyRentalScreen extends ConsumerWidget {
  const MyRentalScreen({super.key, this.onSelectTab});

  /// Switches the tenant shell tab (used by quick links). When null,
  /// quick links fall back to pushing their routes.
  final ValueChanged<int>? onSelectTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenancy = ref.watch(activeTenancyProvider).valueOrNull;
    final house = ref.watch(myRentalHouseProvider).valueOrNull;
    final room = ref.watch(myRentalRoomProvider).valueOrNull;
    final profileName = ref.watch(appUserProvider).valueOrNull?.name.trim();
    final nameSource = (profileName != null && profileName.isNotEmpty)
        ? profileName
        : tenancy?.tenantName.trim();
    final firstName = (nameSource == null || nameSource.isEmpty)
        ? null
        : nameSource.split(' ').first;

    if (tenancy == null) {
      return const EmptyState(
        title: 'No active rental',
        icon: Icons.home_outlined,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Text(
          firstName == null ? 'Hi there' : 'Hi, $firstName',
          style: AppTextStyles.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 16),
        HouseImageCard(
          title: house?.name ?? tenancy.houseName,
          address: house?.address ?? '',
          imageUrls: house?.photoUrls ?? const [],
          details:
              '${room?.label ?? tenancy.roomLabel} · '
              '${tenancy.monthlyRate.peso}/mo',
        ),
        const SizedBox(height: 16),
        _RentalDetailsCard(
          rows: [
            (
              'Room',
              room != null
                  ? '${room.label} · ${room.type.label}'
                  : tenancy.roomLabel,
            ),
            ('Monthly rent', '${tenancy.monthlyRate.peso}/mo'),
            ('Monthly due day', 'Day ${tenancy.dueDay}'),
            if (tenancy.moveInDate != null)
              (
                'First rent due',
                tenancy.dueDateFor(tenancy.moveInDate!).shortDate,
              ),
            ('Deposit', tenancy.depositAmount.peso),
            ('Move-in', tenancy.moveInDate?.shortDate ?? '-'),
          ],
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Quick links'),
        const SizedBox(height: 12),
        _QuickLinks(onSelectTab: onSelectTab),
        if (house != null) ...[
          const SizedBox(height: 24),
          const SectionHeader(title: 'About your house'),
          HouseInfoSection(house: house),
        ],
      ],
    );
  }
}

/// Dark rental summary card, styled like the guest Browse promo card.
class _RentalDetailsCard extends StatelessWidget {
  const _RentalDetailsCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      elevation: 1.5,
      shadowColor: const Color(0x1F000000),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: -38,
            child: Container(
              width: 118,
              height: 118,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -46,
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Rental details',
                  style: AppTextStyles.screenTitle.copyWith(
                    fontSize: 17,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: Colors.white.withValues(alpha: 0.14)),
                const SizedBox(height: 6),
                for (final row in rows) _DetailRow(row.$1, row.$2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontSize: 12.5,
                color: Colors.white70,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickLinks extends StatelessWidget {
  const _QuickLinks({this.onSelectTab});

  /// Tenant shell tab order: Rental, Payments, Requests, News, Messages.
  final ValueChanged<int>? onSelectTab;

  void _go(BuildContext context, int tab, String route) {
    if (onSelectTab != null) {
      onSelectTab!(tab);
    } else {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickLink(
            icon: Icons.payments_outlined,
            label: 'Payments',
            onTap: () => _go(context, 1, RouteNames.tenantPayments),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickLink(
            icon: Icons.build_outlined,
            label: 'Requests',
            onTap: () => _go(context, 2, RouteNames.tenantRequests),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickLink(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Messages',
            onTap: () => _go(context, 4, RouteNames.tenantMessages),
          ),
        ),
      ],
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.ink,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
