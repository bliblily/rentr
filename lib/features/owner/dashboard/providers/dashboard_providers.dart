import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import '../../rooms/providers/room_providers.dart';

final houseTenanciesProvider = StreamProvider.autoDispose
    .family<List<Tenancy>, String>((ref, houseId) {
      final ownerId = ref.watch(currentUserIdProvider);
      if (ownerId == null) return Stream.value(const []);
      return ref
          .watch(tenancyRepositoryProvider)
          .watchActiveForHouse(houseId, ownerId);
    });

final housePaymentsProvider = StreamProvider.autoDispose
    .family<List<PaymentRecord>, String>((ref, houseId) {
      final ownerId = ref.watch(currentUserIdProvider);
      if (ownerId == null) return Stream.value(const []);
      return ref
          .watch(paymentRepositoryProvider)
          .watchForHouse(houseId, ownerId);
    });

final houseRequestsProvider = StreamProvider.autoDispose
    .family<List<MaintenanceRequest>, String>((ref, houseId) {
      final ownerId = ref.watch(currentUserIdProvider);
      if (ownerId == null) return Stream.value(const []);
      return ref
          .watch(maintenanceRepositoryProvider)
          .watchForHouse(houseId, ownerId);
    });

class DashboardStats {
  const DashboardStats({
    required this.expected,
    required this.collected,
    required this.overdue,
    required this.openRequests,
    required this.occupiedRooms,
    required this.totalRooms,
  });

  final num expected;
  final num collected;
  final int overdue;
  final int openRequests;
  final int occupiedRooms;
  final int totalRooms;

  double get progress =>
      expected <= 0 ? 0 : (collected / expected).clamp(0.0, 1.0).toDouble();
}

/// Numbers for the owner dashboard (one house, current month).
final dashboardStatsProvider = Provider.autoDispose
    .family<AsyncValue<DashboardStats>, String>((ref, houseId) {
      final tenancies = ref.watch(houseTenanciesProvider(houseId));
      final payments = ref.watch(housePaymentsProvider(houseId));
      final requests = ref.watch(houseRequestsProvider(houseId));
      final rooms = ref.watch(roomsOfHouseProvider(houseId));

      final all = <AsyncValue<Object?>>[tenancies, payments, requests, rooms];
      for (final a in all) {
        if (a.hasError) {
          return AsyncError<DashboardStats>(
            a.error!,
            a.stackTrace ?? StackTrace.current,
          );
        }
      }
      if (!all.every((a) => a.hasValue)) {
        return const AsyncLoading<DashboardStats>();
      }

      final now = DateTime.now();
      final monthKey = now.monthKey;
      final tenancyList = tenancies.valueOrNull!;
      final thisMonth = {
        for (final p in payments.valueOrNull!.where((p) => p.month == monthKey))
          p.tenancyId: p,
      };

      final expected = tenancyList.fold<num>(
        0,
        (sum, t) => sum + t.monthlyRate,
      );
      final collected = thisMonth.values.fold<num>(
        0,
        (sum, p) => sum + p.amountPaid,
      );
      final overdue = tenancyList
          .where(
            (t) =>
                t.paymentStatusFor(now, thisMonth[t.id], now) ==
                PaymentStatus.overdue,
          )
          .length;
      final roomList = rooms.valueOrNull!;

      return AsyncData(
        DashboardStats(
          expected: expected,
          collected: collected,
          overdue: overdue,
          openRequests: requests.valueOrNull!.where((r) => r.isOpen).length,
          occupiedRooms: roomList.where((r) => r.isOccupied).length,
          totalRooms: roomList.length,
        ),
      );
    });
