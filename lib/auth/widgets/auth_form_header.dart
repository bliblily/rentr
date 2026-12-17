import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rentr/app/theme/theme.dart';

/// Rentr wordmark, title and optional subtitle.
class AuthFormHeader extends StatelessWidget {
  const AuthFormHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/images/rentr_logo.svg',
              width: 34,
              height: 34,
            ),
            const SizedBox(width: 10),
            Text('Rentr', style: AppTextStyles.logo(size: 30)),
          ],
        ),
        const SizedBox(height: 24),
        Text(title, style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: AppTextStyles.caption),
        ],
      ],
    );
  }
}
