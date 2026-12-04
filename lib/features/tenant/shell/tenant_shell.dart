import 'package:flutter/material.dart';
import 'package:rentr/shared/shared.dart';
import '../announcements/screens/announcements_screen.dart';
import '../maintenance/screens/my_requests_screen.dart';
import '../my_rental/screens/my_rental_screen.dart';
import '../payments/screens/payments_screen.dart';

/// Confirmed tenant: rental, payments, requests and announcements.
class TenantShell extends StatefulWidget {
  const TenantShell({super.key});

  @override
  State<TenantShell> createState() => _TenantShellState();
}

class _TenantShellState extends State<TenantShell> {
  int _index = 0;

  static const _items = [
    AppNavItem(icon: Icons.home_outlined, label: 'Rental'),
    AppNavItem(icon: Icons.payments_outlined, label: 'Payments'),
    AppNavItem(icon: Icons.build_outlined, label: 'Requests'),
    AppNavItem(icon: Icons.campaign_outlined, label: 'News'),
  ];

  static const _pages = [
    MyRentalScreen(), // was ComingSoon('My rental')
    TenantPaymentsScreen(), // was ComingSoon('Payments')
    MyRequestsScreen(), // was ComingSoon('Maintenance requests')
    TenantAnnouncementsScreen(), // was ComingSoon('Announcements')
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
