import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/models/models.dart';

final houseByIdProvider = StreamProvider.autoDispose.family<BoardingHouse?, String>(
  (ref, houseId) => ref.watch(houseRepositoryProvider).watchHouse(houseId),
);
