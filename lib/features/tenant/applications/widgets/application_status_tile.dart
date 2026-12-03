import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/application_providers.dart';

/// One application: house, room, date and status. Tap a pending one to withdraw it.
class ApplicationStatusTile extends ConsumerWidget {
  const ApplicationStatusTile({super.key, required this.application});

  final Application application;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final created = application.createdAt;
    return InfoListTile(
      title: application.houseName,
      subtitle: [
        application.roomLabel,
        if (created != null) 'Applied ${created.shortDate}',
      ].join(' · '),
      leadingIcon: Icons.meeting_room_outlined,
      trailing: StatusBadge.application(application.status),
      onTap: application.isPending ? () => _withdraw(context, ref) : null,
    );
  }

  Future<void> _withdraw(BuildContext context, WidgetRef ref) async {
    final choice = await BottomActionSheet.show<bool>(
      context,
      title: '${application.houseName} · ${application.roomLabel}',
      actions: const [
        SheetAction(
          label: 'Withdraw application',
          value: true,
          icon: Icons.undo_rounded,
          destructive: true,
        ),
      ],
    );
    if (choice != true || !context.mounted) return;

    final controller = ref.read(applicationControllerProvider.notifier);
    final ok = await controller.withdraw(application.id);
    if (!context.mounted) return;
    if (ok) {
      context.showSuccess('Application withdrawn');
    } else {
      context.showError(controller.errorMessage);
    }
  }
}