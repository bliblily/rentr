import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/app/theme/theme.dart';

/// Error message with an optional retry. Pass the caught [error] or a [message].
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.error, this.message, this.onRetry});

  final Object? error;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final text = message ?? (error == null ? AppStrings.genericError : ErrorMapper.message(error!));
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 40, color: AppColors.mute),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                child: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
