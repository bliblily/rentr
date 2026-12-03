import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';

class SubscriptionController extends ActionNotifier {
  /// Activates [plan] right away. Payment is settled outside the app, so there
  /// is no proof-of-payment form or review step.
  Future<bool> subscribe(SubscriptionPlan plan) => run(() async {
        final user = ref.read(appUserProvider).valueOrNull;
        if (user == null) throw const AppException('Please sign in again.');
        await ref.read(subscriptionRepositoryProvider).activate(user.uid, plan);
      });
}

final subscriptionControllerProvider =
    AsyncNotifierProvider<SubscriptionController, void>(SubscriptionController.new);
