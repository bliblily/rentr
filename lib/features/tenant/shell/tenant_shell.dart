import 'package:flutter/material.dart';
import 'package:rentr/shared/shared.dart';
import '../announcements/screens/announcements_screen.dart';
import '../maintenance/screens/my_requests_screen.dart';
import '../my_rental/screens/my_rental_screen.dart';
import '../payments/screens/payments_screen.dart';

/// Confirmed tenant: rental, payments, requests, announcements and messages.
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
    AppNavItem(icon: Icons.chat_bubble_outline_rounded, label: 'Messages'),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      MyRentalScreen(
        onSelectTab: (index) => setState(() => _index = index),
      ),
      const TenantPaymentsScreen(),
      const MyRequestsScreen(),
      const TenantAnnouncementsScreen(),
      const TenantMessagesScreen(embedded: true),
    ];

    return Scaffold(
      appBar: const RentrAppBar(),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: AppBottomNav(
        items: _items,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
