import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

final pendingApplicationsProvider = StreamProvider.autoDispose
    .family<List<Application>, String>((ref, houseId) {
      final ownerId = ref.watch(currentUserIdProvider);
      if (ownerId == null) return Stream.value(const []);
      return ref
          .watch(applicationRepositoryProvider)
          .watchPendingForHouse(houseId, ownerId);
    });

final tenancyByIdProvider = StreamProvider.autoDispose.family<Tenancy?, String>(
  (ref, tenancyId) =>
      ref.watch(tenancyRepositoryProvider).watchTenancy(tenancyId),
);

/// Manually encoded payment records of one tenancy, newest month first.
final tenancyPaymentsProvider = StreamProvider.autoDispose
    .family<List<PaymentRecord>, String>(
      (ref, tenancyId) {
        final ownerId = ref.watch(currentUserIdProvider);
        if (ownerId == null) return Stream.value(const []);
        return ref
            .watch(paymentRepositoryProvider)
            .watchForTenancy(tenancyId, ownerId);
      },
    );
