import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';

final localPrefsServiceProvider = Provider<LocalPrefsService>((ref) => LocalPrefsService());

class NotificationPrefsNotifier extends AsyncNotifier<NotificationPrefs> {
  @override
  Future<NotificationPrefs> build() =>
      ref.read(localPrefsServiceProvider).loadNotificationPrefs();

  Future<void> save(NotificationPrefs next) async {
    state = AsyncData(next);
    await ref.read(localPrefsServiceProvider).saveNotificationPrefs(next);
  }
}

final notificationPrefsProvider =
    AsyncNotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(
  NotificationPrefsNotifier.new,
);
