import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/models/models.dart';

final roomsOfHouseProvider = StreamProvider.autoDispose.family<List<Room>, String>(
  (ref, houseId) => ref.watch(roomRepositoryProvider).watchRooms(houseId),
);

final roomByIdProvider = StreamProvider.autoDispose.family<Room?, ({String houseId, String roomId})>(
  (ref, key) => ref.watch(roomRepositoryProvider).watchRoom(key.houseId, key.roomId),
);
