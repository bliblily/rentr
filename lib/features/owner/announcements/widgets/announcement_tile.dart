import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/announcement_providers.dart';

/// An announcement with a 3-dot menu to delete it.
class OwnerAnnouncementTile extends ConsumerWidget {
  const OwnerAnnouncementTile({super.key, required this.announcement});

  final Announcement announcement;

  Future<void> _showMenu(BuildContext context, WidgetRef ref) async {
    final choice = await BottomActionSheet.show<String>(
      context,
      title: announcement.title,
      actions: const [
        SheetAction(
          label: 'Delete announcement',
          value: 'delete',
          icon: Icons.delete_outline_rounded,
          destructive: true,
        ),
      ],
    );
    if (choice != 'delete' || !context.mounted) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete this announcement?',
      message: 'Tenants will no longer see it.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final controller = ref.read(announcementControllerProvider.notifier);
    final ok = await controller.delete(announcement.id);
    if (!context.mounted) return;
    if (ok) {
      context.showSuccess('Announcement deleted');
    } else {
      context.showError(controller.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnnouncementCard(
      announcement: announcement,
      onMenu: () => _showMenu(context, ref),
    );
  }
}
