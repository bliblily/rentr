import 'package:flutter/material.dart';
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
        Text('Rentr', style: AppTextStyles.logo(size: 30)),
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
