import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/shared/shared.dart';
import '../dashboard/screens/owner_dashboard_screen.dart';
import '../rooms/screens/rooms_screen.dart';
import 'owner_tab_provider.dart';
import '../tenants/screens/tenants_screen.dart';

/// Owner area: bottom navigation with one tab per feature.
class OwnerShell extends ConsumerWidget {
  const OwnerShell({super.key});

  static const _items = [
    AppNavItem(icon: Icons.dashboard_outlined, label: 'Home'),
    AppNavItem(icon: Icons.meeting_room_outlined, label: 'Rooms'),
    AppNavItem(icon: Icons.people_outline_rounded, label: 'Tenants'),
    AppNavItem(icon: Icons.payments_outlined, label: 'Rent'),
    AppNavItem(icon: Icons.more_horiz_rounded, label: 'More'),
  ];

  // TODO phase 5+: tenants, rentals, more (maintenance, announcements, inquiries)
  static const _pages = [
    OwnerDashboardScreen(),
    OwnerRoomsScreen(),
    OwnerTenantsScreen(),
    ComingSoon('Rental monitoring'),
    ComingSoon('Maintenance, announcements, inquiries'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(ownerTabIndexProvider);
    return Scaffold(
      appBar: const RentrAppBar(),
      body: IndexedStack(index: index, children: _pages),
      bottomNavigationBar: AppBottomNav(
        items: _items,
        currentIndex: index,
        onTap: (i) => ref.read(ownerTabIndexProvider.notifier).state = i,
      ),
    );
  }
}
