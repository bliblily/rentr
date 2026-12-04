import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

final houseInquiriesProvider = StreamProvider.autoDispose.family<List<Inquiry>, String>(
  (ref, houseId) => ref.watch(inquiryRepositoryProvider).watchForHouse(houseId),
);

class OwnerInquiryController extends ActionNotifier {
  Future<bool> markRead(String inquiryId) =>
      run(() => ref.read(inquiryRepositoryProvider).markRead(inquiryId));

  Future<bool> reply(String inquiryId, String text) =>
      run(() => ref.read(inquiryRepositoryProvider).reply(inquiryId, text));
}

final ownerInquiryControllerProvider =
    AsyncNotifierProvider<OwnerInquiryController, void>(OwnerInquiryController.new);
