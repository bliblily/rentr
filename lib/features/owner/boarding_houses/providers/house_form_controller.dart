import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// Everything the house form collects. Photos may be local (not uploaded yet).
class HouseDraft {
  const HouseDraft({
    this.id,
    required this.name,
    required this.address,
    this.description = '',
    this.contactNumber = '',
    this.curfew = '',
    this.rules = '',
    this.amenities = const [],
    this.photos = const [],
    this.isPublished = true,
  });

  /// Null when adding a new house.
  final String? id;
  final String name;
  final String address;
  final String description;
  final String contactNumber;
  final String curfew;
  final String rules;
  final List<String> amenities;
  final List<PhotoItem> photos;
  final bool isPublished;
}

class HouseFormController extends ActionNotifier {
  /// Uploads new photos to Cloudinary, then creates or updates the house.
  Future<bool> save(HouseDraft draft) => run(() async {
        final user = ref.read(appUserProvider).valueOrNull;
        if (user == null) throw const AppException('Please sign in again.');
        final repo = ref.read(houseRepositoryProvider);

        final isNew = draft.id == null;
        if (isNew && !ref.read(canAddHouseProvider)) {
          throw const AppException('Plan limit reached. Upgrade your plan to add more houses.');
        }
        final id = draft.id ?? repo.newId();
        final photoUrls = await ref
            .read(cloudinaryServiceProvider)
            .resolvePhotos(draft.photos, folder: CloudinaryFolders.house(id));

        final house = BoardingHouse(
          id: id,
          ownerId: user.uid,
          name: draft.name,
          address: draft.address,
          description: draft.description,
          contactNumber: draft.contactNumber,
          curfew: draft.curfew,
          rules: draft.rules,
          amenities: draft.amenities,
          photoUrls: photoUrls,
          isPublished: draft.isPublished,
        );
        if (isNew) {
          await repo.create(house);
          ref.read(selectedHouseIdProvider.notifier).state = id;
        } else {
          await repo.update(house);
        }
      });

  Future<bool> delete(String houseId) => run(() async {
        await ref.read(houseRepositoryProvider).deleteCascade(houseId);
        if (ref.read(selectedHouseIdProvider) == houseId) {
          ref.read(selectedHouseIdProvider.notifier).state = null;
        }
      });
}

final houseFormControllerProvider =
    AsyncNotifierProvider<HouseFormController, void>(HouseFormController.new);
