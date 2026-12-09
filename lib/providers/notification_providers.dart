import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

import 'action_notifier.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

final myNotificationsProvider =
    StreamProvider.autoDispose<List<AppNotification>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchForUser(uid);
});

final unreadNotificationCountProvider = Provider.autoDispose<int>((ref) {
  final notifications = ref.watch(myNotificationsProvider).valueOrNull ?? const [];
  return notifications.where((notification) => !notification.read).length;
});

class NotificationController extends ActionNotifier {
  Future<bool> markRead(String notificationId) => run(() async {
        final uid = ref.read(currentUserIdProvider);
        if (uid == null) throw const AppException('Please sign in again.');
        await ref
            .read(notificationRepositoryProvider)
            .markRead(uid, notificationId);
      });

  Future<bool> markAllRead(List<String> notificationIds) => run(() async {
        final uid = ref.read(currentUserIdProvider);
        if (uid == null) throw const AppException('Please sign in again.');
        await ref
            .read(notificationRepositoryProvider)
            .markAllRead(uid, notificationIds);
      });
}

final notificationControllerProvider =
    AsyncNotifierProvider<NotificationController, void>(
  NotificationController.new,
);
