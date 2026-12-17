import 'package:flutter/material.dart';
import 'package:rentr/shared/shared.dart';

import '../applications/screens/my_applications_screen.dart';
import '../browse/screens/browse_houses_screen.dart';
import '../claim/screens/claim_rental_screen.dart';

/// Tenant before confirmation: browse houses and track applications only.
class GuestShell extends StatefulWidget {
  const GuestShell({super.key});

  @override
  State<GuestShell> createState() => _GuestShellState();
}

class _GuestShellState extends State<GuestShell> {
  int _index = 0;

  static const _items = [
    AppNavItem(icon: Icons.search_rounded, label: 'Browse'),
    AppNavItem(icon: Icons.assignment_outlined, label: 'Applications'),
    AppNavItem(icon: Icons.vpn_key_outlined, label: 'Claim'),
  ];

  static const _pages = [
    BrowseHousesScreen(),
    MyApplicationsScreen(),
    ClaimRentalScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RentrAppBar(),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: AppBottomNav(
        items: _items,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
