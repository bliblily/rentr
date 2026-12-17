import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/app/theme/theme.dart';

import '../cards/app_card.dart';
import '../feedback/status_badge.dart';
import '../images/network_image_with_fallback.dart';

/// Room summary: label and type, monthly rate, optional tenant name, status badge.
class RoomCard extends StatelessWidget {
  const RoomCard({
    super.key,
    required this.room,
    this.tenantName,
    this.trailing,
    this.onTap,
    this.showPhoto = false,
    this.fallbackImageUrls = const [],
  });

  final Room room;
  final String? tenantName;

  /// Replaces the default status badge (e.g. an Apply button for tenants).
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showPhoto;
  final List<String> fallbackImageUrls;

  @override
  Widget build(BuildContext context) {
    final imageUrl = room.photoUrls.isNotEmpty
        ? room.photoUrls.first
        : fallbackImageUrls.isNotEmpty
        ? fallbackImageUrls.first
        : null;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final photoWidth = constraints.maxWidth / 2;
          final photoHeight = photoWidth * 3 / 4;
          return Row(
            crossAxisAlignment: showPhoto
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (showPhoto) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: SizedBox(
                    width: photoWidth,
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: NetworkImageWithFallback(
                        url: imageUrl,
                        icon: Icons.bed_outlined,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: SizedBox(
                  height: showPhoto ? photoHeight : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${room.label} · ${room.type.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (showPhoto)
                        Text(
                          'Up to ${Formatters.count(room.capacity, 'person')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption,
                        ),
                      if (showPhoto)
                        const Spacer()
                      else
                        const SizedBox(height: 3),
                      Text(
                        '${room.monthlyRate.peso}/mo${tenantName == null ? '' : ' · $tenantName'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: showPhoto
                            ? AppTextStyles.caption.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w600,
                              )
                            : AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: showPhoto ? photoHeight : null,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [trailing ?? StatusBadge.room(room.status)],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
