import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

final houseInquiriesProvider = StreamProvider.autoDispose
    .family<List<Inquiry>, String>((ref, houseId) {
      final ownerId = ref.watch(currentUserIdProvider);
      if (ownerId == null) return Stream.value(const []);
      return ref
          .watch(inquiryRepositoryProvider)
          .watchForHouse(houseId, ownerId);
    });

class OwnerInquiryController extends ActionNotifier {
  Future<bool> markRead(String inquiryId) =>
      run(() => ref.read(inquiryRepositoryProvider).markRead(inquiryId));
}

final ownerInquiryControllerProvider =
    AsyncNotifierProvider<OwnerInquiryController, void>(
      OwnerInquiryController.new,
    );
