import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// The signed-in tenant's applications, newest first.
final myApplicationsProvider = StreamProvider.autoDispose<List<Application>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(applicationRepositoryProvider).watchForTenant(uid);
});

/// Ids of rooms the tenant already has a pending application for.
final pendingRoomIdsProvider = Provider.autoDispose<Set<String>>((ref) {
  final apps = ref.watch(myApplicationsProvider).valueOrNull ?? const <Application>[];
  return {for (final a in apps) if (a.isPending) a.roomId};
});

class ApplicationController extends ActionNotifier {
  Future<bool> apply({
    required BoardingHouse house,
    required Room room,
    String message = '',
  }) =>
      run(() async {
        final user = ref.read(appUserProvider).valueOrNull;
        if (user == null) throw const AppException('Please sign in again.');
        if (!room.isVacant) throw const AppException('This room is no longer available.');
        await ref.read(applicationRepositoryProvider).apply(Application(
              id: '', // assigned by the repository
              tenantId: user.uid,
              tenantName: user.name,
              houseId: house.id,
              houseName: house.name,
              roomId: room.id,
              roomLabel: room.label,
              message: message,
            ));
      });

  Future<bool> withdraw(String applicationId) =>
      run(() => ref.read(applicationRepositoryProvider).withdraw(applicationId));
}

final applicationControllerProvider =
    AsyncNotifierProvider<ApplicationController, void>(ApplicationController.new);