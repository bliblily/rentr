import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';

/// One maintenance request in a list.
class MaintenanceTile extends StatelessWidget {
  const MaintenanceTile({super.key, required this.request, required this.onTap});

  final MaintenanceRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final created = request.createdAt;
    return InfoListTile(
      title: request.title,
      subtitle: [
        request.roomLabel,
        request.tenantName,
        if (created != null) created.shortDate,
      ].join(' · '),
      leadingIcon: Icons.build_outlined,
      trailing: StatusBadge.request(request.status),
      onTap: onTap,
    );
  }
}
