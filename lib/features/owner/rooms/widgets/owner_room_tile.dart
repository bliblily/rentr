import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';
import '../providers/room_form_controller.dart';

/// Room card with an action sheet: edit, mark under repair / vacant, delete.
class OwnerRoomTile extends ConsumerWidget {
  const OwnerRoomTile({super.key, required this.room, this.tenantName});

  final Room room;
  final String? tenantName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RoomCard(room: room, tenantName: tenantName, onTap: () => _showMenu(context, ref));
  }

  Future<void> _showMenu(BuildContext context, WidgetRef ref) async {
    final choice = await BottomActionSheet.show<String>(
      context,
      title: room.label,
      actions: [
        const SheetAction(label: 'Edit room', value: 'edit', icon: Icons.edit_outlined),
        if (room.status == RoomStatus.vacant)
          const SheetAction(label: 'Mark under repair', value: 'repair', icon: Icons.build_outlined),
        if (room.status == RoomStatus.underRepair)
          const SheetAction(label: 'Mark vacant', value: 'vacant', icon: Icons.check_circle_outline),
        if (!room.isOccupied)
          const SheetAction(
            label: 'Delete room',
            value: 'delete',
            icon: Icons.delete_outline_rounded,
            destructive: true,
          ),
      ],
    );
    if (!context.mounted || choice == null) return;

    final controller = ref.read(roomFormControllerProvider.notifier);
    switch (choice) {
      case 'edit':
        context.push(RouteNames.ownerRoomEdit(room.houseId, room.id));
      case 'repair':
        await _finish(context, controller, controller.setStatus(room, RoomStatus.underRepair));
      case 'vacant':
        await _finish(context, controller, controller.setStatus(room, RoomStatus.vacant));
      case 'delete':
        final confirmed = await ConfirmDialog.show(
          context,
          title: 'Delete ${room.label}?',
          message: 'This cannot be undone.',
          confirmLabel: 'Delete',
          destructive: true,
        );
        if (confirmed && context.mounted) {
          await _finish(context, controller, controller.delete(room), success: 'Room deleted');
        }
    }
  }

  Future<void> _finish(
    BuildContext context,
    RoomFormController controller,
    Future<bool> action, {
    String? success,
  }) async {
    final ok = await action;
    if (!context.mounted) return;
    if (!ok) {
      context.showError(controller.errorMessage);
    } else if (success != null) {
      context.showSuccess(success);
    }
  }
}
