import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title.toUpperCase(), style: AppTextStyles.sectionLabel)),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
