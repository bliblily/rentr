import 'package:flutter/material.dart';

import '../utils/snackbar_utils.dart';

extension ContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get text => theme.textTheme;
  ColorScheme get colors => theme.colorScheme;
  Size get screenSize => MediaQuery.sizeOf(this);

  void unfocus() => FocusScope.of(this).unfocus();
  void showSuccess(String message) => SnackbarUtils.success(this, message);
  void showError(String message) => SnackbarUtils.error(this, message);
}
