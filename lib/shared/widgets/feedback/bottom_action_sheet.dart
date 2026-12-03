import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

class SheetAction<T> {
  const SheetAction({required this.label, required this.value, this.icon, this.destructive = false});

  final String label;
  final T value;
  final IconData? icon;
  final bool destructive;
}

abstract final class BottomActionSheet {
  /// Shows a list of actions and returns the chosen value (null if dismissed).
  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    required List<SheetAction<T>> actions,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            for (final a in actions)
              ListTile(
                leading: a.icon == null
                    ? null
                    : Icon(a.icon, color: a.destructive ? AppColors.danger : AppColors.ink),
                title: Text(
                  a.label,
                  style: TextStyle(color: a.destructive ? AppColors.danger : AppColors.ink),
                ),
                onTap: () => Navigator.pop(ctx, a.value),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
