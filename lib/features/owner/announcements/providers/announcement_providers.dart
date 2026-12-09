import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

final houseAnnouncementsProvider = StreamProvider.autoDispose
    .family<List<Announcement>, String>((ref, houseId) {
      final ownerId = ref.watch(currentUserIdProvider);
      if (ownerId == null) return Stream.value(const []);
      return ref
          .watch(announcementRepositoryProvider)
          .watchForOwnerHouse(houseId, ownerId);
    });

class AnnouncementController extends ActionNotifier {
  Future<bool> post({
    required String houseId,
    required String title,
    required String body,
  }) => run(() async {
    final user = ref.read(appUserProvider).valueOrNull;
    if (user == null) throw const AppException('Please sign in again.');
    await ref
        .read(announcementRepositoryProvider)
        .create(
          Announcement(
            id: '', // assigned by Firestore
            houseId: houseId,
            title: title,
            body: body,
            authorId: user.uid,
          ),
        );
  });

  Future<bool> delete(String announcementId) => run(
    () => ref.read(announcementRepositoryProvider).delete(announcementId),
  );
}

final announcementControllerProvider =
    AsyncNotifierProvider<AnnouncementController, void>(
      AnnouncementController.new,
    );
