import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

class RoomDraft {
  const RoomDraft({
    this.id,
    required this.houseId,
    required this.label,
    required this.type,
    required this.monthlyRate,
    this.capacity = 1,
    this.description = '',
    this.amenities = const [],
    this.photos = const [],
    this.status = RoomStatus.vacant,
  });

  /// Null when adding a new room.
  final String? id;
  final String houseId;
  final String label;
  final RoomType type;
  final num monthlyRate;
  final int capacity;
  final String description;
  final List<String> amenities;
  final List<PhotoItem> photos;
  final RoomStatus status;
}

class RoomFormController extends ActionNotifier {
  /// Uploads new photos to Cloudinary, then creates or updates the room.
  Future<bool> save(RoomDraft draft) => run(() async {
    final repo = ref.read(roomRepositoryProvider);
    final id = draft.id ?? repo.newId(draft.houseId);
    final photoUrls = await ref
        .read(cloudinaryServiceProvider)
        .resolvePhotos(
          draft.photos,
          folder: CloudinaryFolders.room(draft.houseId, id),
        );

    final room = Room(
      id: id,
      houseId: draft.houseId,
      label: draft.label,
      type: draft.type,
      monthlyRate: draft.monthlyRate,
      status: draft.status,
      capacity: draft.capacity,
      description: draft.description,
      amenities: draft.amenities,
      photoUrls: photoUrls,
    );
    if (draft.id == null) {
      await repo.create(room);
    } else {
      final ownerId = ref.read(currentUserIdProvider);
      if (ownerId == null) {
        throw const AppException('Please sign in again.');
      }
      await repo.update(room, ownerId: ownerId);
    }
  });

  Future<bool> setStatus(Room room, RoomStatus status) => run(
    () => ref
        .read(roomRepositoryProvider)
        .setStatus(room.houseId, room.id, status),
  );

  Future<bool> delete(Room room) => run(() async {
    if (room.isOccupied) {
      throw const AppException(
        'End the tenancy before deleting an occupied room.',
      );
    }
    await ref.read(roomRepositoryProvider).delete(room.houseId, room.id);
  });
}

final roomFormControllerProvider =
    AsyncNotifierProvider<RoomFormController, void>(RoomFormController.new);
