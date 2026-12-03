import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/app/theme/theme.dart';

import '../cards/app_card.dart';
import '../feedback/status_badge.dart';

/// Room summary: label and type, monthly rate, optional tenant name, status badge.
class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.room, this.tenantName, this.trailing, this.onTap});

  final Room room;
  final String? tenantName;

  /// Replaces the default status badge (e.g. an Apply button for tenants).
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${room.label} · ${room.type.label}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${room.monthlyRate.peso}/mo${tenantName == null ? '' : ' · $tenantName'}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ?? StatusBadge.room(room.status),
        ],
      ),
    );
  }
}
