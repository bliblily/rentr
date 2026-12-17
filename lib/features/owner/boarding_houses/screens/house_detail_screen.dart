import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';
import 'package:rentr/providers/providers.dart';

import '../../rooms/providers/room_providers.dart';
import '../../shell/owner_tab_provider.dart';
import '../providers/house_providers.dart';
import '../widgets/house_menu.dart';

/// Details of one boarding house: photo carousel, stats, info, manage rooms.
class HouseDetailScreen extends ConsumerWidget {
  const HouseDetailScreen({super.key, required this.houseId});

  final String houseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(houseByIdProvider(houseId))
        .when(
          loading: () => const Scaffold(body: LoadingView()),
          error: (e, _) => Scaffold(
            appBar: AppBar(),
            body: ErrorView(error: e),
          ),
          data: (house) => house == null
              ? Scaffold(
                  appBar: AppBar(),
                  body: const EmptyState(title: 'House not found'),
                )
              : _Body(house: house),
        );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.house});

  final BoardingHouse house;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms =
        ref.watch(roomsOfHouseProvider(house.id)).valueOrNull ?? const <Room>[];
    final occupied = rooms.where((r) => r.isOccupied).length;
    final cheapest = rooms.isEmpty
        ? null
        : rooms.map((r) => r.monthlyRate).reduce((a, b) => a < b ? a : b);
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.neutralBg,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 280,
                child: ImageCarousel(urls: house.photoUrls, dotsBottom: 14),
              ),
              Positioned(
                top: top + 8,
                left: 16,
                child: _RoundButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back',
                  onTap: () => context.pop(),
                ),
              ),
              Positioned(
                top: top + 8,
                right: 16,
                child: _RoundButton(
                  icon: Icons.more_vert_rounded,
                  tooltip: 'More options',
                  onTap: () => showHouseMenu(
                    context,
                    ref,
                    house,
                    closeAfterDelete: true,
                  ),
                ),
              ),
            ],
          ),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
            ),
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  house.name,
                  style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.mute,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        house.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _HouseStatCard(
                        icon: Icons.bed_outlined,
                        value: '${rooms.length}',
                        label: 'Rooms',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HouseStatCard(
                        icon: Icons.people_outline_rounded,
                        value: '$occupied',
                        label: 'Occupied',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HouseStatCard(
                        icon: Icons.payments_outlined,
                        value: cheapest == null ? '-' : cheapest.peso,
                        label: 'From / month',
                      ),
                    ),
                  ],
                ),
                if (!house.isPublished) ...[
                  const SizedBox(height: 12),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: StatusBadge(
                      'Hidden from tenants',
                      tone: BadgeTone.warning,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                HouseInfoSection(house: house),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Manage rooms',
                  onPressed: () {
                    ref.read(selectedHouseIdProvider.notifier).state = house.id;
                    ref.read(ownerTabIndexProvider.notifier).state =
                        OwnerTab.rooms;
                    context.go(RouteNames.ownerHome);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HouseStatCard extends StatelessWidget {
  const _HouseStatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      color: AppColors.neutralBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.neutral),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: AppTextStyles.statNumber.copyWith(fontSize: 19),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: const Color(0xF0FFFFFF),
        elevation: 2,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}
