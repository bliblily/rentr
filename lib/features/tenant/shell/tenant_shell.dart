import 'package:flutter/material.dart';
import 'package:rentr/shared/shared.dart';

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

  // TODO phase 7: my rental, payments, requests, announcements
  static const _pages = [
    ComingSoon('My rental'),
    ComingSoon('Payments'),
    ComingSoon('Maintenance requests'),
    ComingSoon('Announcements'),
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
