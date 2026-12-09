import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenForErrors(context, ref, notificationControllerProvider);
    final notifications = ref.watch(myNotificationsProvider);
    final loading = ref.watch(notificationControllerProvider).isLoading;
    final prefs = ref.watch(notificationPrefsProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          notifications.whenOrNull(
                data: (items) => items.any((item) => !item.read)
                    ? TextButton(
                        onPressed: loading
                            ? null
                            : () => ref
                                  .read(notificationControllerProvider.notifier)
                                  .markAllRead(
                                    items
                                        .where((item) => !item.read)
                                        .map((item) => item.id)
                                        .toList(),
                                  ),
                        child: const Text('Mark all read'),
                      )
                    : null,
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: notifications.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(error: error),
        data: (items) => Column(
          children: [
            if (prefs?.push ?? true)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final enabled = await NotificationService.enablePush();
                      if (!context.mounted) return;
                      if (!enabled) {
                        context.showError(
                          'Allow notifications in your device or browser settings to receive push alerts.',
                        );
                        return;
                      }
                      final current = ref
                          .read(notificationPrefsProvider)
                          .valueOrNull;
                      if (current != null) {
                        await ref
                            .read(notificationPrefsProvider.notifier)
                            .save(current.copyWith(push: true));
                      }
                      if (context.mounted) {
                        context.showSuccess('Push notifications enabled');
                      }
                    },
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Enable push alerts'),
                  ),
                ),
              ),
            Expanded(
              child: items.isEmpty
                  ? const EmptyState(
                      title: 'You’re all caught up',
                      message:
                          'New announcements and updates will appear here.',
                      icon: Icons.notifications_none_rounded,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) => _NotificationTile(
                        notification: items[index],
                        onTap: () =>
                            _openNotification(context, ref, items[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNotification(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
    if (!notification.read) {
      final marked = await ref
          .read(notificationControllerProvider.notifier)
          .markRead(notification.id);
      if (!marked || !context.mounted) return;
    }
    final link = notification.link;
    if (link != null && link.isNotEmpty && context.mounted) {
      await context.push(link);
    }
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    color: notification.read ? AppColors.surface : AppColors.neutralBg,
    onTap: onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          _iconFor(notification.type),
          color: notification.read ? AppColors.mute : AppColors.accent,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.title,
                style: TextStyle(
                  fontWeight: notification.read
                      ? FontWeight.w500
                      : FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(notification.body, style: AppTextStyles.caption),
              if (notification.createdAt != null) ...[
                const SizedBox(height: 6),
                Text(
                  notification.createdAt!.shortDate,
                  style: AppTextStyles.caption.copyWith(fontSize: 11),
                ),
              ],
            ],
          ),
        ),
        if (!notification.read)
          const Padding(
            padding: EdgeInsets.only(top: 5, left: 8),
            child: Icon(Icons.circle, size: 8, color: AppColors.accent),
          ),
      ],
    ),
  );

  IconData _iconFor(String type) => switch (type) {
    'announcement' => Icons.campaign_outlined,
    'dues_posted' || 'payment_completed' => Icons.payments_outlined,
    'maintenance_request' || 'maintenance_completed' => Icons.build_outlined,
    'inquiry' || 'inquiry_message' => Icons.chat_bubble_outline_rounded,
    'application_update' => Icons.assignment_outlined,
    _ => Icons.notifications_outlined,
  };
}
