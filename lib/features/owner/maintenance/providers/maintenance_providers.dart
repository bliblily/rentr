import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';

enum RequestFilter { open, done }

final requestFilterProvider =
    StateProvider.autoDispose<RequestFilter>((ref) => RequestFilter.open);

final requestByIdProvider = StreamProvider.autoDispose.family<MaintenanceRequest?, String>(
  (ref, requestId) => ref.watch(maintenanceRepositoryProvider).watchRequest(requestId),
);

class MaintenanceController extends ActionNotifier {
  /// Changes the status and (optionally) leaves a note for the tenant.
  Future<bool> updateStatus(String requestId, RequestStatus status, {String? ownerNote}) => run(
        () => ref
            .read(maintenanceRepositoryProvider)
            .updateStatus(requestId, status, ownerNote: ownerNote),
      );
}

final maintenanceControllerProvider =
    AsyncNotifierProvider<MaintenanceController, void>(MaintenanceController.new);
