import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// The boarding house the tenant lives in.
final myRentalHouseProvider = StreamProvider.autoDispose<BoardingHouse?>((ref) {
  final tenancy = ref.watch(activeTenancyProvider).valueOrNull;
  if (tenancy == null) return Stream.value(null);
  return ref.watch(houseRepositoryProvider).watchHouse(tenancy.houseId);
});

/// The room the tenant lives in, including its utility-included amenities.
final myRentalRoomProvider = StreamProvider.autoDispose<Room?>((ref) {
  final tenancy = ref.watch(activeTenancyProvider).valueOrNull;
  if (tenancy == null) return Stream.value(null);
  return ref
      .watch(roomRepositoryProvider)
      .watchRoom(tenancy.houseId, tenancy.roomId);
});
