import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// Text typed in the search pill.
final browseQueryProvider = StateProvider<String>((ref) => '');

enum BrowseAvailability { all, availableOnly }

extension BrowseAvailabilityX on BrowseAvailability {
  String get label => switch (this) {
    BrowseAvailability.all => 'All places',
    BrowseAvailability.availableOnly => 'Available now',
  };
}

enum BrowsePriceRange {
  any,
  budget, // <= 3000
  mid, // 3001 - 6000
  premium, // > 6000
}

extension BrowsePriceRangeX on BrowsePriceRange {
  String get label => switch (this) {
    BrowsePriceRange.any => 'Any price',
    BrowsePriceRange.budget => 'Budget',
    BrowsePriceRange.mid => 'Mid-range',
    BrowsePriceRange.premium => 'Premium',
  };

  String get description => switch (this) {
    BrowsePriceRange.any => 'No price limit',
    BrowsePriceRange.budget => 'Up to ₱3,000 / month',
    BrowsePriceRange.mid => '₱3,001 – ₱6,000 / month',
    BrowsePriceRange.premium => 'Above ₱6,000 / month',
  };

  bool matches(num? fromRate) {
    if (fromRate == null) return this == BrowsePriceRange.any;
    return switch (this) {
      BrowsePriceRange.any => true,
      BrowsePriceRange.budget => fromRate <= 3000,
      BrowsePriceRange.mid => fromRate > 3000 && fromRate <= 6000,
      BrowsePriceRange.premium => fromRate > 6000,
    };
  }
}

class BrowseFilters {
  const BrowseFilters({
    this.availability = BrowseAvailability.all,
    this.priceRange = BrowsePriceRange.any,
    this.amenities = const <String>{},
    this.types = const <RoomType>{},
  });

  final BrowseAvailability availability;
  final BrowsePriceRange priceRange;
  final Set<String> amenities;
  final Set<RoomType> types;

  int get activeCount {
    var count = 0;
    if (availability != BrowseAvailability.all) count++;
    if (priceRange != BrowsePriceRange.any) count++;
    count += amenities.length;
    count += types.length;
    return count;
  }

  BrowseFilters copyWith({
    BrowseAvailability? availability,
    BrowsePriceRange? priceRange,
    Set<String>? amenities,
    Set<RoomType>? types,
  }) {
    return BrowseFilters(
      availability: availability ?? this.availability,
      priceRange: priceRange ?? this.priceRange,
      amenities: amenities ?? this.amenities,
      types: types ?? this.types,
    );
  }
}

final browseFiltersProvider = StateProvider<BrowseFilters>(
  (ref) => const BrowseFilters(),
);

final savedHouseIdsProvider = StreamProvider.autoDispose<List<String>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(const <String>[]);
  return ref.watch(savedHouseRepositoryProvider).watchSavedHouseIds(uid);
});

final publishedHousesProvider = StreamProvider.autoDispose<List<BoardingHouse>>(
  (ref) => ref.watch(houseRepositoryProvider).watchPublishedHouses(),
);

/// Vacant rooms across all houses (collection group query).
final allVacantRoomsProvider = StreamProvider.autoDispose<List<Room>>(
  (ref) => ref.watch(roomRepositoryProvider).watchAllVacantRooms(),
);

final tenantHouseProvider = StreamProvider.autoDispose
    .family<BoardingHouse?, String>(
      (ref, houseId) => ref.watch(houseRepositoryProvider).watchHouse(houseId),
    );

final vacantRoomsOfHouseProvider = StreamProvider.autoDispose
    .family<List<Room>, String>(
      (ref, houseId) =>
          ref.watch(roomRepositoryProvider).watchVacantRooms(houseId),
    );

final tenantRoomProvider = StreamProvider.autoDispose
    .family<Room?, ({String houseId, String roomId})>(
      (ref, key) =>
          ref.watch(roomRepositoryProvider).watchRoom(key.houseId, key.roomId),
    );

/// A house card on the Browse screen.
class BrowseItem {
  const BrowseItem({
    required this.house,
    required this.vacantCount,
    this.fromRate,
  });

  final BoardingHouse house;
  final int vacantCount;

  /// Cheapest vacant room, null when there is none.
  final num? fromRate;
}

/// Published houses with vacancy info, filtered by search and browse filters.
/// Houses with vacancies come first.
final browseItemsProvider = Provider.autoDispose<AsyncValue<List<BrowseItem>>>((
  ref,
) {
  final houses = ref.watch(publishedHousesProvider);
  final rooms = ref.watch(allVacantRoomsProvider);
  final query = ref.watch(browseQueryProvider).trim().toLowerCase();
  final filters = ref.watch(browseFiltersProvider);

  for (final a in <AsyncValue<Object?>>[houses, rooms]) {
    if (a.hasError) {
      return AsyncError<List<BrowseItem>>(
        a.error!,
        a.stackTrace ?? StackTrace.current,
      );
    }
  }
  if (!houses.hasValue || !rooms.hasValue) {
    return const AsyncLoading<List<BrowseItem>>();
  }

  final vacantByHouse = <String, List<Room>>{};
  for (final room in rooms.valueOrNull!) {
    vacantByHouse.putIfAbsent(room.houseId, () => []).add(room);
  }

  final items = <BrowseItem>[];
  for (final house in houses.valueOrNull!) {
    final text = '${house.name} ${house.address} ${house.amenities.join(' ')}'
        .toLowerCase();
    if (query.isNotEmpty && !text.contains(query)) continue;

    final vacant = vacantByHouse[house.id] ?? const <Room>[];
    num? from;
    for (final r in vacant) {
      if (from == null || r.monthlyRate < from) from = r.monthlyRate;
    }

    if (filters.availability == BrowseAvailability.availableOnly &&
        vacant.isEmpty) {
      continue;
    }
    if (!filters.priceRange.matches(from)) continue;
    if (filters.types.isNotEmpty &&
        !vacant.any((room) => filters.types.contains(room.type))) {
      continue;
    }
    if (filters.amenities.isNotEmpty) {
      final availableAmenities = <String>{
        ...house.amenities.map((a) => a.toLowerCase()),
        for (final room in vacant)
          ...room.amenities.map((a) => a.toLowerCase()),
      };
      final hasAll = filters.amenities.every(
        (a) => availableAmenities.contains(a.toLowerCase()),
      );
      if (!hasAll) continue;
    }

    items.add(
      BrowseItem(house: house, vacantCount: vacant.length, fromRate: from),
    );
  }
  items.sort(
    (a, b) => (b.vacantCount > 0 ? 1 : 0) - (a.vacantCount > 0 ? 1 : 0),
  );
  return AsyncData(items);
});
