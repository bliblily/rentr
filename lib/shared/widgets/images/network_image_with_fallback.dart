import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';

/// Cached network image that fills its parent, with a placeholder when the
/// url is missing or fails to load.
class NetworkImageWithFallback extends StatelessWidget {
  const NetworkImageWithFallback({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.icon = Icons.apartment_rounded,
    this.maxWidth = 1000,
  });

  final String? url;
  final BoxFit fit;
  final IconData icon;

  /// Cloudinary images are requested at most this wide (auto format and quality).
  final int maxWidth;

  Widget get _placeholder => ColoredBox(
        color: AppColors.neutralBg,
        child: Center(child: Icon(icon, size: 36, color: AppColors.mute)),
      );

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return _placeholder;
    return CachedNetworkImage(
      imageUrl: CloudinaryUrl.optimized(u, width: maxWidth),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, __) => const ColoredBox(color: AppColors.neutralBg),
      errorWidget: (_, __, ___) => _placeholder,
    );
  }
}
