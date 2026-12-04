import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

import 'app_card.dart';

/// An announcement: title, message and date. Shows a 3-dot button when [onMenu] is set.
class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({super.key, required this.announcement, this.onMenu});

  final Announcement announcement;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final date = announcement.createdAt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  announcement.title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              if (onMenu != null)
                IconButton(
                  tooltip: 'Options',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.more_vert_rounded),
                  onPressed: onMenu,
                ),
            ],
          ),
          if (announcement.body.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(announcement.body),
          ],
          if (date != null) ...[
            const SizedBox(height: 8),
            Text(date.shortDate, style: AppTextStyles.caption),
          ],
        ],
      ),
    );
  }
}
