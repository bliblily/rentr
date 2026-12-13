import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/repositories/repositories.dart';

import 'firebase_providers.dart';

final authRepositoryProvider = Provider<AuthRepository>(
    (ref) => AuthRepository(ref.watch(firebaseAuthProvider), ref.watch(firestoreProvider)));
final userRepositoryProvider =
    Provider<UserRepository>((ref) => UserRepository(ref.watch(firestoreProvider)));
final houseRepositoryProvider =
    Provider<HouseRepository>((ref) => HouseRepository(ref.watch(firestoreProvider)));
final roomRepositoryProvider =
    Provider<RoomRepository>((ref) => RoomRepository(ref.watch(firestoreProvider)));
final savedHouseRepositoryProvider = Provider<SavedHouseRepository>(
    (ref) => SavedHouseRepository(ref.watch(firestoreProvider)));
final applicationRepositoryProvider =
    Provider<ApplicationRepository>((ref) => ApplicationRepository(ref.watch(firestoreProvider)));
final tenancyRepositoryProvider =
    Provider<TenancyRepository>((ref) => TenancyRepository(ref.watch(firestoreProvider)));
final paymentRepositoryProvider =
    Provider<PaymentRepository>((ref) => PaymentRepository(ref.watch(firestoreProvider)));
final maintenanceRepositoryProvider =
    Provider<MaintenanceRepository>((ref) => MaintenanceRepository(ref.watch(firestoreProvider)));
final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => NotificationRepository(ref.watch(firestoreProvider)));
final announcementRepositoryProvider =
    Provider<AnnouncementRepository>((ref) => AnnouncementRepository(ref.watch(firestoreProvider)));
final inquiryRepositoryProvider =
    Provider<InquiryRepository>((ref) => InquiryRepository(ref.watch(firestoreProvider)));
final subscriptionRepositoryProvider =
    Provider<SubscriptionRepository>((ref) => SubscriptionRepository(ref.watch(firestoreProvider)));
