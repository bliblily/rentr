import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/app/theme/theme.dart';

enum AvatarMenuAction { profile, settings, help, logout }

/// Circle avatar (photo or initials) that opens Profile, Settings, Help and Log out.
class AvatarMenuButton extends StatelessWidget {
  const AvatarMenuButton({
    super.key,
    required this.name,
    required this.email,
    required this.onSelected,
    this.photoUrl,
  });

  final String name;
  final String email;
  final String? photoUrl;
  final ValueChanged<AvatarMenuAction> onSelected;

  PopupMenuItem<AvatarMenuAction> _item(AvatarMenuAction action, IconData icon, String label,
      {bool destructive = false}) {
    final color = destructive ? AppColors.danger : AppColors.ink;
    return PopupMenuItem<AvatarMenuAction>(
      value: action,
      height: 46,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<AvatarMenuAction>(
      tooltip: 'Account menu',
      onSelected: onSelected,
      offset: const Offset(0, 48),
      color: AppColors.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusLg)),
      itemBuilder: (_) => [
        PopupMenuItem<AvatarMenuAction>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
              Text(email, style: AppTextStyles.caption),
            ],
          ),
        ),
        const PopupMenuDivider(),
        _item(AvatarMenuAction.profile, Icons.person_outline_rounded, 'Profile'),
        _item(AvatarMenuAction.settings, Icons.tune_rounded, 'Settings'),
        _item(AvatarMenuAction.help, Icons.help_outline_rounded, 'Help and support'),
        _item(AvatarMenuAction.logout, Icons.logout_rounded, 'Log out', destructive: true),
      ],
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(child: UserAvatar(name: name, photoUrl: photoUrl)),
      ),
    );
  }
}

/// Circle with the user's photo, or their initials on the accent color.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.photoUrl, this.radius = 19});

  final String name;
  final String? photoUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    final hasPhoto = url != null && url.isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.accent,
      backgroundImage: (url != null && url.isNotEmpty) ? CachedNetworkImageProvider(url) : null,
      child: hasPhoto
          ? null
          : Text(
              name.initials,
              style: TextStyle(color: Colors.white, fontSize: radius * 0.68, fontWeight: FontWeight.w600),
            ),
    );
  }
}
