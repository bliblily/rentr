import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';
import '../providers/house_form_controller.dart';

/// Starts the add-house flow. Owners without an active plan (or over their
/// plan's house limit) are sent to the plans screen instead.
void openAddHouse(BuildContext context, WidgetRef ref) {
  if (!ref.read(canAddHouseProvider)) {
    context.push(RouteNames.ownerPaywall);
    return;
  }
  context.push(RouteNames.ownerHouseNew);
}

/// The 3-dot menu of a boarding house: edit or delete (with confirmation).
Future<void> showHouseMenu(
  BuildContext context,
  WidgetRef ref,
  BoardingHouse house, {
  bool closeAfterDelete = false,
}) async {
  final choice = await BottomActionSheet.show<String>(
    context,
    title: house.name,
    actions: const [
      SheetAction(label: 'Edit boarding house', value: 'edit', icon: Icons.edit_outlined),
      SheetAction(
        label: 'Delete boarding house',
        value: 'delete',
        icon: Icons.delete_outline_rounded,
        destructive: true,
      ),
    ],
  );
  if (!context.mounted || choice == null) return;

  if (choice == 'edit') {
    context.push(RouteNames.ownerHouseEdit(house.id));
    return;
  }

  final confirmed = await ConfirmDialog.show(
    context,
    title: 'Delete ${house.name}?',
    message: 'This also removes its rooms, applications, requests and announcements. '
        'This cannot be undone.',
    confirmLabel: 'Delete',
    destructive: true,
  );
  if (!confirmed || !context.mounted) return;

  final controller = ref.read(houseFormControllerProvider.notifier);
  final ok = await controller.delete(house.id);
  if (!context.mounted) return;
  if (ok) {
    context.showSuccess('Boarding house deleted');
    if (closeAfterDelete) context.pop();
  } else {
    context.showError(controller.errorMessage);
  }
}
