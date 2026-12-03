import 'package:flutter/material.dart';
import 'empty_state.dart';

/// Temporary placeholder for screens that are not built yet.
class ComingSoon extends StatelessWidget {
  const ComingSoon(this.title, {super.key, this.icon = Icons.construction_outlined});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      EmptyState(title: title, message: 'Not built yet.', icon: icon);
}
