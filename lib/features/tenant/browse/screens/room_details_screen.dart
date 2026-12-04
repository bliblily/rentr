import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../applications/providers/application_providers.dart';
import '../providers/browse_providers.dart';
import '../widgets/apply_room_sheet.dart';

/// One room: photos, rate, details and the Apply button.
class TenantRoomDetailsScreen extends ConsumerWidget {
  const TenantRoomDetailsScreen({super.key, required this.houseId, required this.roomId});

  final String houseId;
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final house = ref.watch(tenantHouseProvider(houseId));
    final room = ref.watch(tenantRoomProvider((houseId: houseId, roomId: roomId)));

    final error = house.error ?? room.error;
    if (error != null) return Scaffold(appBar: AppBar(), body: ErrorView(error: error));
    if (!house.hasValue || !room.hasValue) return const Scaffold(body: LoadingView());

    final h = house.valueOrNull;
    final r = room.valueOrNull;
    if (h == null || r == null) {
      return Scaffold(appBar: AppBar(), body: const EmptyState(title: 'Room not found'));
    }
    return _Body(house: h, room: r);
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.house, required this.room});

  final BoardingHouse house;
  final Room room;

  Future<void> _apply(BuildContext context, WidgetRef ref) async {
    final message = await ApplyRoomSheet.show(
      context,
      houseName: house.name,
      roomLabel: room.label,
    );
    if (message == null || !context.mounted) return;

    final ok = await ref
        .read(applicationControllerProvider.notifier)
        .apply(house: house, room: room, message: message);
    if (ok && context.mounted) {
      context.showSuccess('Application sent. The owner will review it.');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenForErrors(context, ref, applicationControllerProvider);
    final loading = ref.watch(applicationControllerProvider).isLoading;
    final pending = ref.watch(pendingRoomIdsProvider).contains(room.id);
    final photos = room.photoUrls.isNotEmpty ? room.photoUrls : house.photoUrls;

    final String label;
    final VoidCallback? onPressed;
    if (pending) {
      label = 'Application pending';
      onPressed = null;
    } else if (!room.isVacant) {
      label = 'No longer available';
      onPressed = null;
    } else {
      label = 'Apply for this room';
      onPressed = () => _apply(context, ref);
    }

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          DetailHero(urls: photos),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(room.label, style: AppTextStyles.screenTitle.copyWith(fontSize: 22)),
                Text(house.name, style: AppTextStyles.caption),
                const SizedBox(height: 12),
                Text(
                  '${room.monthlyRate.peso} / month',
                  style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _Fact(icon: Icons.bed_outlined, text: room.type.label),
                    const SizedBox(width: 16),
                    _Fact(
                      icon: Icons.people_outline_rounded,
                      text: 'Up to ${Formatters.count(room.capacity, 'person').replaceFirst('${room.capacity} ', '')}',
                    ),
                  ],
                ),
                if (room.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(room.description),
                ],
                if (room.amenities.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  AmenityPills(room.amenities),
                ],
                const SizedBox(height: 24),
                PrimaryButton(label: label, loading: loading, onPressed: onPressed),
                const SizedBox(height: 8),
                SecondaryButton(
                  label: 'Send inquiry',
                  icon: Icons.question_answer_outlined,
                  onPressed: () =>
                      context.push(RouteNames.guestInquiry(house.id, roomId: room.id)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.mute),
        const SizedBox(width: 6),
        Text(text, style: AppTextStyles.caption.copyWith(fontSize: 13)),
      ],
    );
  }
}