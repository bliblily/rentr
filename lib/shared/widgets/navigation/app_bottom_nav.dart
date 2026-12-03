import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

class AppNavItem {
  const AppNavItem({required this.icon, required this.label, this.selectedIcon});

  final IconData icon;
  final IconData? selectedIcon;

  /// Used for accessibility and tooltips (labels are hidden visually).
  final String label;
}

/// Icon-only bottom navigation. Active icon is accent colored (see app theme).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon ?? item.icon),
              label: item.label,
              tooltip: item.label,
            ),
        ],
      ),
    );
  }
}
