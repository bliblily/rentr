import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';

/// Base for controllers that run one action at a time (save, delete, submit).
/// The state is loading while an action runs and holds the error if it failed.
abstract class ActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Runs [action]. Returns true on success, false if it threw (see `state.error`).
  Future<bool> run(Future<void> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    return !state.hasError;
  }

  /// User-facing message of the last failure.
  String get errorMessage =>
      state.hasError ? ErrorMapper.message(state.error!) : AppStrings.genericError;
}

/// Call inside build(): shows a snackbar when the controller's action fails.
void listenForErrors(
  BuildContext context,
  WidgetRef ref,
  ProviderListenable<AsyncValue<void>> provider,
) {
  ref.listen<AsyncValue<void>>(provider, (previous, next) {
    if (next is AsyncError<void>) context.showError(ErrorMapper.message(next.error));
  });
}
