import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';

/// Announcements from the house the tenant lives in, newest first.
final myAnnouncementsProvider = StreamProvider.autoDispose<List<Announcement>>((ref) {
  final tenancy = ref.watch(activeTenancyProvider).valueOrNull;
  if (tenancy == null) return Stream.value(const []);
  return ref.watch(announcementRepositoryProvider).watchForHouse(tenancy.houseId);
});
