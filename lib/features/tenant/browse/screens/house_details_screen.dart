import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';

import '../../applications/providers/application_providers.dart';
import '../providers/browse_providers.dart';

/// A boarding house as a tenant sees it: photos, info and vacant rooms.
class TenantHouseDetailsScreen extends ConsumerWidget {
  const TenantHouseDetailsScreen({super.key, required this.houseId});

  final String houseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(tenantHouseProvider(houseId))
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
    final rooms = ref.watch(vacantRoomsOfHouseProvider(house.id));
    final pending = ref.watch(pendingRoomIdsProvider);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          DetailHero(urls: house.photoUrls),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  house.name,
                  style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
                ),
                Text(house.address, style: AppTextStyles.caption),
                const SizedBox(height: 16),
                HouseInfoSection(house: house),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Ask the owner a question',
                  icon: Icons.question_answer_outlined,
                  onPressed: () =>
                      context.push(RouteNames.guestInquiry(house.id)),
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Available rooms'),
                rooms.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: LoadingView(),
                  ),
                  error: (e, _) => ErrorView(error: e),
                  data: (list) => list.isEmpty
                      ? const EmptyState(
                          title: 'No vacancies right now',
                          icon: Icons.meeting_room_outlined,
                        )
                      : Column(
                          children: [
                            for (final room in list)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: RoomCard(
                                  room: room,
                                  showPhoto: true,
                                  fallbackImageUrls: house.photoUrls,
                                  trailing: pending.contains(room.id)
                                      ? const StatusBadge(
                                          'Pending',
                                          tone: BadgeTone.warning,
                                        )
                                      : const Icon(Icons.chevron_right_rounded),
                                  onTap: () => context.push(
                                    RouteNames.guestRoom(house.id, room.id),
                                  ),
                                ),
                              ),
                          ],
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
