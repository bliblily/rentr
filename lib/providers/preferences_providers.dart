import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';

import 'auth_providers.dart';
import 'firebase_providers.dart';

final localPrefsServiceProvider = Provider<LocalPrefsService>(
  (ref) => LocalPrefsService(),
);

class NotificationPrefsNotifier extends AsyncNotifier<NotificationPrefs> {
  @override
  Future<NotificationPrefs> build() async {
    final local = await ref
        .read(localPrefsServiceProvider)
        .loadNotificationPrefs();
    final uid = ref.watch(currentUserIdProvider);
    if (uid == null) return local;

    final userRef = ref
        .read(firestoreProvider)
        .collection(FirestorePaths.users)
        .doc(uid);
    final snapshot = await userRef.get();
    final data = snapshot.data()?['notificationPrefs'];
    if (data is Map<String, dynamic>) {
      return NotificationPrefs(
        push: data['push'] as bool? ?? local.push,
        rent: data['rent'] as bool? ?? local.rent,
        news: data['news'] as bool? ?? local.news,
      );
    }

    await userRef.set({
      'notificationPrefs': _toMap(local),
    }, SetOptions(merge: true));
    return local;
  }

  Future<void> save(NotificationPrefs next) async {
    await ref.read(localPrefsServiceProvider).saveNotificationPrefs(next);
    final uid = ref.read(currentUserIdProvider);
    if (uid != null) {
      await ref
          .read(firestoreProvider)
          .collection(FirestorePaths.users)
          .doc(uid)
          .set({'notificationPrefs': _toMap(next)}, SetOptions(merge: true));
    }
    state = AsyncData(next);
  }

  Map<String, bool> _toMap(NotificationPrefs prefs) => {
    'push': prefs.push,
    'rent': prefs.rent,
    'news': prefs.news,
  };
}

final notificationPrefsProvider =
    AsyncNotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(
      NotificationPrefsNotifier.new,
    );
