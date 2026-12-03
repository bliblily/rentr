import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';
import '../../boarding_houses/widgets/house_menu.dart';
import '../../boarding_houses/widgets/house_switcher.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../providers/room_providers.dart';
import '../widgets/owner_room_tile.dart';

/// Rooms of the selected boarding house (owner Rooms tab).
class OwnerRoomsScreen extends ConsumerWidget {
  const OwnerRoomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final house = ref.watch(selectedHouseProvider);
    if (house == null) {
      return EmptyState(
        title: 'No boarding house yet',
        message: 'Add a boarding house first, then add its rooms.',
        icon: Icons.home_work_outlined,
        actionLabel: 'Add boarding house',
        onAction: () => openAddHouse(context, ref),
      );
    }

    final rooms = ref.watch(roomsOfHouseProvider(house.id));
    final tenancies = ref.watch(houseTenanciesProvider(house.id)).valueOrNull ?? const <Tenancy>[];
    final tenantByRoom = {for (final t in tenancies) t.roomId: t.tenantName};

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.ownerRoomNew(house.id)),
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add room'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 96),
        children: [
          Text('Rooms', style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
          const SizedBox(height: 12),
          const HouseSwitcher(),
          const SizedBox(height: 16),
          rooms.when(
            loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
            error: (e, _) => ErrorView(error: e),
            data: (list) => list.isEmpty
                ? const EmptyState(
                    title: 'No rooms yet',
                    message: 'Tap Add room to create the first one.',
                    icon: Icons.meeting_room_outlined,
                  )
                : Column(
                    children: [
                      for (final room in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: OwnerRoomTile(room: room, tenantName: tenantByRoom[room.id]),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
