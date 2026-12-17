import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

import 'action_notifier.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';
import 'session_providers.dart';

final ownerActiveTenanciesProvider = StreamProvider.autoDispose<List<Tenancy>>((
  ref,
) {
  final user = ref.watch(appUserProvider).valueOrNull;
  if (user == null || !user.isOwner) return Stream.value(const []);
  return ref
      .watch(tenancyRepositoryProvider)
      .watchActiveForOwner(user.uid)
      .map(
        (items) => items
            .where((item) => !item.tenantId.startsWith('manual-'))
            .toList(),
      );
});

final tenancyMessagesProvider = StreamProvider.autoDispose
    .family<List<TenancyMessage>, String>(
      (ref, tenancyId) =>
          ref.watch(tenancyRepositoryProvider).watchMessages(tenancyId),
    );

/// Newest message in a tenancy conversation, for inbox previews.
final latestTenancyMessageProvider = StreamProvider.autoDispose
    .family<TenancyMessage?, String>(
      (ref, tenancyId) => ref
          .watch(tenancyRepositoryProvider)
          .watchMessages(tenancyId)
          .map((items) => items.isEmpty ? null : items.last),
    );

final messagingTenancyProvider = StreamProvider.autoDispose
    .family<Tenancy?, String>(
      (ref, tenancyId) =>
          ref.watch(tenancyRepositoryProvider).watchTenancy(tenancyId),
    );

class TenancyMessageController extends ActionNotifier {
  Future<bool> send(String tenancyId, String text) => run(() async {
    final user = ref.read(appUserProvider).valueOrNull;
    if (user == null) {
      throw const AppException('Please sign in again.');
    }
    final tenancy = user.isTenant
        ? ref.read(activeTenancyProvider).valueOrNull
        : null;
    if (user.isTenant && tenancy?.id != tenancyId) {
      throw const AppException(
        'Messages are only available for your active tenancy.',
      );
    }
    await ref
        .read(tenancyRepositoryProvider)
        .sendMessage(
          tenancyId: tenancyId,
          senderId: user.uid,
          senderName: user.name,
          text: text,
        );
  });
}

final tenancyMessageControllerProvider =
    AsyncNotifierProvider<TenancyMessageController, void>(
      TenancyMessageController.new,
    );
