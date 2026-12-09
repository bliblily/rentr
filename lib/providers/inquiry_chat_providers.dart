import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

import 'action_notifier.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

final inquiryMessagesProvider =
    StreamProvider.autoDispose.family<List<InquiryMessage>, String>(
  (ref, inquiryId) =>
      ref.watch(inquiryRepositoryProvider).watchMessages(inquiryId),
);

class InquiryChatController extends ActionNotifier {
  Future<bool> send(String inquiryId, String text) => run(() async {
    final user = ref.read(appUserProvider).valueOrNull;
    if (user == null) throw const AppException('Please sign in again.');
    await ref.read(inquiryRepositoryProvider).sendMessage(
      inquiryId: inquiryId,
      senderId: user.uid,
      senderName: user.name,
      text: text,
    );
  });
}

final inquiryChatControllerProvider =
    AsyncNotifierProvider<InquiryChatController, void>(
  InquiryChatController.new,
);
