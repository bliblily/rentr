import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// Text typed in the search pill.
final browseQueryProvider = StateProvider<String>((ref) => '');

final publishedHousesProvider = StreamProvider.autoDispose<List<BoardingHouse>>(
  (ref) => ref.watch(houseRepositoryProvider).watchPublishedHouses(),
);

/// Vacant rooms across all houses (collection group query).
final allVacantRoomsProvider = StreamProvider.autoDispose<List<Room>>(
  (ref) => ref.watch(roomRepositoryProvider).watchAllVacantRooms(),
);

final tenantHouseProvider = StreamProvider.autoDispose.family<BoardingHouse?, String>(
  (ref, houseId) => ref.watch(houseRepositoryProvider).watchHouse(houseId),
);

final vacantRoomsOfHouseProvider = StreamProvider.autoDispose.family<List<Room>, String>(
  (ref, houseId) => ref.watch(roomRepositoryProvider).watchVacantRooms(houseId),
);

final tenantRoomProvider =
    StreamProvider.autoDispose.family<Room?, ({String houseId, String roomId})>(
  (ref, key) => ref.watch(roomRepositoryProvider).watchRoom(key.houseId, key.roomId),
);

/// A house card on the Browse screen.
class BrowseItem {
  const BrowseItem({required this.house, required this.vacantCount, this.fromRate});

  final BoardingHouse house;
  final int vacantCount;

  /// Cheapest vacant room, null when there is none.
  final num? fromRate;
}

/// Published houses with vacancy info, filtered by the search text.
/// Houses with vacancies come first.
final browseItemsProvider = Provider.autoDispose<AsyncValue<List<BrowseItem>>>((ref) {
  final houses = ref.watch(publishedHousesProvider);
  final rooms = ref.watch(allVacantRoomsProvider);
  final query = ref.watch(browseQueryProvider).trim().toLowerCase();

  for (final a in <AsyncValue<Object?>>[houses, rooms]) {
    if (a.hasError) {
      return AsyncError<List<BrowseItem>>(a.error!, a.stackTrace ?? StackTrace.current);
    }
  }
  if (!houses.hasValue || !rooms.hasValue) return const AsyncLoading<List<BrowseItem>>();

  final vacantByHouse = <String, List<Room>>{};
  for (final room in rooms.valueOrNull!) {
    vacantByHouse.putIfAbsent(room.houseId, () => []).add(room);
  }

  final items = <BrowseItem>[];
  for (final house in houses.valueOrNull!) {
    final text = '${house.name} ${house.address}'.toLowerCase();
    if (query.isNotEmpty && !text.contains(query)) continue;

    final vacant = vacantByHouse[house.id] ?? const <Room>[];
    num? from;
    for (final r in vacant) {
      if (from == null || r.monthlyRate < from) from = r.monthlyRate;
    }
    items.add(BrowseItem(house: house, vacantCount: vacant.length, fromRate: from));
  }
  items.sort((a, b) => (b.vacantCount > 0 ? 1 : 0) - (a.vacantCount > 0 ? 1 : 0));
  return AsyncData(items);
});