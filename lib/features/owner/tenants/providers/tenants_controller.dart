import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// The agreed terms of a tenancy.
class TenancyTerms {
  const TenancyTerms({
    required this.monthlyRate,
    required this.dueDay,
    this.deposit = 0,
    this.moveInDate,
  });

  final num monthlyRate;

  /// Day of the month rent is due (1 to 31).
  final int dueDay;
  final num deposit;
  final DateTime? moveInDate;
}

class TenantsController extends ActionNotifier {
  /// Approves the application: creates the tenancy and marks the room occupied.
  /// The tenant's app unlocks by itself once the tenancy exists.
  Future<bool> approve(Application application, TenancyTerms terms) => run(
        () => ref.read(tenancyRepositoryProvider).approveApplication(
              application: application,
              monthlyRate: terms.monthlyRate,
              dueDay: terms.dueDay,
              depositAmount: terms.deposit,
              moveInDate: terms.moveInDate,
            ),
      );

  Future<bool> reject(String applicationId) =>
      run(() => ref.read(applicationRepositoryProvider).reject(applicationId));

  /// For a current tenant who has no Rentr account.
  Future<bool> addManualTenant({
    required BoardingHouse house,
    required Room room,
    required String tenantName,
    required TenancyTerms terms,
  }) =>
      run(() async {
        await ref.read(tenancyRepositoryProvider).addManualTenant(
              tenantName: tenantName,
              houseId: house.id,
              houseName: house.name,
              roomId: room.id,
              roomLabel: room.label,
              monthlyRate: terms.monthlyRate,
              dueDay: terms.dueDay,
              depositAmount: terms.deposit,
              moveInDate: terms.moveInDate,
            );
      });

  Future<bool> updateTerms(String tenancyId, TenancyTerms terms) => run(
        () => ref.read(tenancyRepositoryProvider).updateTerms(
              tenancyId,
              monthlyRate: terms.monthlyRate,
              dueDay: terms.dueDay,
              depositAmount: terms.deposit,
            ),
      );

  /// Ends the tenancy and makes the room vacant. Payment records are kept.
  Future<bool> endTenancy(Tenancy tenancy) =>
      run(() => ref.read(tenancyRepositoryProvider).end(tenancy));
}

final tenantsControllerProvider =
    AsyncNotifierProvider<TenantsController, void>(TenantsController.new);