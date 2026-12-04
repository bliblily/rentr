import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// The tenant's own inquiries (with any replies), newest first.
final myInquiriesProvider = StreamProvider.autoDispose<List<Inquiry>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(inquiryRepositoryProvider).watchForTenant(uid);
});

class InquiryController extends ActionNotifier {
  /// [room] is optional: leave it null for a general question about the house.
  Future<bool> send({
    required BoardingHouse house,
    Room? room,
    required String message,
  }) =>
      run(() async {
        final user = ref.read(appUserProvider).valueOrNull;
        if (user == null) throw const AppException('Please sign in again.');
        await ref.read(inquiryRepositoryProvider).send(Inquiry(
              id: '', // assigned by Firestore
              houseId: house.id,
              houseName: house.name,
              roomId: room?.id,
              roomLabel: room?.label,
              tenantId: user.uid,
              tenantName: user.name,
              message: message,
            ));
      });
}

final inquiryControllerProvider =
    AsyncNotifierProvider<InquiryController, void>(InquiryController.new);
