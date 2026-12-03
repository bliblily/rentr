import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/tenants_controller.dart';
import 'tenancy_terms_sheet.dart';

/// A pending application with Approve and Reject.
class ApplicationCard extends ConsumerWidget {
  const ApplicationCard({super.key, required this.application});

  final Application application;

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    final room = await ref
        .read(roomRepositoryProvider)
        .getRoom(application.houseId, application.roomId);
    if (!context.mounted) return;
    if (room == null) {
      context.showError('This room no longer exists.');
      return;
    }
    if (!room.isVacant) {
      context.showError('This room is no longer vacant.');
      return;
    }

    final terms = await TenancyTermsSheet.show(
      context,
      title: 'Approve ${application.tenantName}',
      confirmLabel: 'Approve and confirm tenant',
      defaultRate: room.monthlyRate,
    );
    if (terms == null || !context.mounted) return;

    final controller = ref.read(tenantsControllerProvider.notifier);
    final ok = await controller.approve(application, terms);
    if (!context.mounted) return;
    if (ok) {
      context.showSuccess('${application.tenantName} is now a tenant of ${application.roomLabel}');
    } else {
      context.showError(controller.errorMessage);
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Reject ${application.tenantName}?',
      message: 'They will see the application as rejected.',
      confirmLabel: 'Reject',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final controller = ref.read(tenantsControllerProvider.notifier);
    final ok = await controller.reject(application.id);
    if (!context.mounted) return;
    if (ok) {
      context.showSuccess('Application rejected');
    } else {
      context.showError(controller.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final created = application.createdAt;
    final busy = ref.watch(tenantsControllerProvider).isLoading;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(name: application.tenantName, radius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.tenantName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${application.roomLabel} · ${application.houseName}',
                      style: AppTextStyles.caption,
                    ),
                    if (created != null)
                      Text('Applied ${created.shortDate}', style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
          if (application.message.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.neutralBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Text(application.message, style: const TextStyle(fontSize: 13)),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Approve',
                  onPressed: busy ? null : () => _approve(context, ref),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SecondaryButton(
                  label: 'Reject',
                  onPressed: busy ? null : () => _reject(context, ref),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}