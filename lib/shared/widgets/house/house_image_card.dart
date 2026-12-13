import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

import '../images/image_carousel.dart';

/// Boarding house card: photo background, name and address bottom-left,
/// optional 3-dot menu top-right, dot indicator when there are several photos.
/// Used by the owner dashboard (with menu) and tenant Browse (with bookmark chip).
class HouseImageCard extends StatelessWidget {
  const HouseImageCard({
    super.key,
    required this.title,
    required this.address,
    this.imageUrls = const [],
    this.details,
    this.onTap,
    this.onMenuPressed,
    this.showBookmark = false,
    this.isSaved = false,
    this.onBookmarkPressed,
    this.height = 178,
  });

  final String title;
  final String address;
  final List<String> imageUrls;

  /// Extra line under the address, e.g. "3 vacant · from ₱3,000".
  final String? details;
  final VoidCallback? onTap;

  /// Shows the 3-dot button when set.
  final VoidCallback? onMenuPressed;
  final bool showBookmark;
  final bool isSaved;
  final VoidCallback? onBookmarkPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    const shadow = [Shadow(blurRadius: 4, color: Color(0x66000000))];
    final hasDots = imageUrls.length > 1;
    return Semantics(
      button: onTap != null,
      label: '$title, $address',
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          child: SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ImageCarousel(urls: imageUrls),
                const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, 0.3, 0.55, 1],
                        colors: [
                          Color(0x59000000),
                          Color(0x00000000),
                          Color(0x00000000),
                          Color(0xB8000000),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: hasDots ? 28 : 14,
                  child: IgnorePointer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            shadows: shadow,
                          ),
                        ),
                        Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            shadows: shadow,
                          ),
                        ),
                        if (details != null)
                          Text(
                            details!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              shadows: shadow,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (onMenuPressed != null)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      tooltip: 'Options for $title',
                      onPressed: onMenuPressed,
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: Colors.white,
                      ),
                    ),
                  )
                else if (showBookmark)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: IconButton.outlined(
                      tooltip: isSaved ? 'Remove saved house' : 'Save house',
                      onPressed: onBookmarkPressed,
                      style: IconButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.transparent,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        fixedSize: const Size(34, 34),
                        padding: EdgeInsets.zero,
                      ),
                      icon: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 18,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
