import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/rental_providers.dart';

/// One tenant's rent for the month: amounts and a status badge.
class RentStatusTile extends StatelessWidget {
  const RentStatusTile({super.key, required this.row, required this.onTap});

  final RentRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = row.tenancy;
    return InfoListTile(
      title: t.tenantName,
      subtitle: '${t.roomLabel} · ${row.paid.peso} of ${row.due.peso}',
      leading: UserAvatar(name: t.tenantName, radius: 22),
      trailing: StatusBadge.payment(row.statusAt(DateTime.now())),
      onTap: onTap,
    );
  }
}
