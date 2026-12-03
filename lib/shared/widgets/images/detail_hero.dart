import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

import 'image_carousel.dart';

/// Photo carousel header for detail pages, with a back button
/// and an optional 3-dot button.
class DetailHero extends StatelessWidget {
  const DetailHero({super.key, required this.urls, this.onMenu, this.height = 280});

  final List<String> urls;
  final VoidCallback? onMenu;
  final double height;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        SizedBox(height: height, child: ImageCarousel(urls: urls, dotsBottom: 14)),
        Positioned(
          top: top + 8,
          left: 16,
          child: _RoundButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ),
        if (onMenu != null)
          Positioned(
            top: top + 8,
            right: 16,
            child: _RoundButton(
              icon: Icons.more_vert_rounded,
              tooltip: 'More options',
              onTap: onMenu!,
            ),
          ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: const Color(0xF0FFFFFF),
        elevation: 2,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, color: AppColors.ink)),
        ),
      ),
    );
  }
}