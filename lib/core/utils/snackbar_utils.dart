import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

abstract final class SnackbarUtils {
  static void success(BuildContext context, String message) =>
      _show(context, message, AppColors.ink);

  static void error(BuildContext context, String message) =>
      _show(context, message, AppColors.danger);

  static void _show(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
