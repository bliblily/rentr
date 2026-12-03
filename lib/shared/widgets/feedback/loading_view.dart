import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(strokeWidth: 3, color: AppColors.ink),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(message!, style: AppTextStyles.caption),
          ],
        ],
      ),
    );
  }
}
