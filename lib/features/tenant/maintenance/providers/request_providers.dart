import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// The tenant's own maintenance requests, newest first.
final myRequestsProvider = StreamProvider.autoDispose<List<MaintenanceRequest>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(maintenanceRepositoryProvider).watchForTenant(uid);
});

class RequestDraft {
  const RequestDraft({required this.title, this.description = '', this.photos = const []});

  final String title;
  final String description;
  final List<PhotoItem> photos;
}

class RequestController extends ActionNotifier {
  /// Uploads the photos to Cloudinary, then saves the request as open.
  Future<bool> submit(RequestDraft draft) => run(() async {
        final user = ref.read(appUserProvider).valueOrNull;
        final tenancy = ref.read(activeTenancyProvider).valueOrNull;
        if (user == null || tenancy == null) {
          throw const AppException('You need an active tenancy to send a request.');
        }

        final repo = ref.read(maintenanceRepositoryProvider);
        final id = repo.newId();
        final photoUrls = await ref
            .read(cloudinaryServiceProvider)
            .resolvePhotos(draft.photos, folder: CloudinaryFolders.request(id));

        await repo.create(MaintenanceRequest(
          id: id,
          tenantId: user.uid,
          tenantName: user.name,
          houseId: tenancy.houseId,
          roomId: tenancy.roomId,
          roomLabel: tenancy.roomLabel,
          title: draft.title,
          description: draft.description,
          photoUrls: photoUrls,
        ));
      });
}

final requestControllerProvider =
    AsyncNotifierProvider<RequestController, void>(RequestController.new);
