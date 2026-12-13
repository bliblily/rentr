import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/repositories/repositories.dart';

import 'social_sign_in_service.dart';

final socialSignInServiceProvider = Provider<SocialSignInService>(
  (ref) => SocialSignInService(),
);

/// Auth actions with loading and error state. Every method returns true on success.
/// Navigation is not done here: the router reacts to [appDestinationProvider].
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    return !state.hasError;
  }

  Future<bool> login(String email, String password) =>
      _run(() => _repo.signInWithEmail(email, password));

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    // Stops the app showing the role screen between account and profile creation.
    ref.read(registeringProvider.notifier).state = true;
    try {
      final ok = await _run(
        () => _repo.registerWithEmail(
          name: name,
          email: email,
          password: password,
          role: role,
        ),
      );
      if (ok) await _sendWelcome(role);
      return ok;
    } finally {
      ref.read(registeringProvider.notifier).state = false;
    }
  }

  /// New social users have no profile yet: the router sends them to the role screen,
  /// which then calls [completeProfile].
  Future<bool> signInWithSocial(SocialProvider provider) => _run(() async {
    final credential = await ref
        .read(socialSignInServiceProvider)
        .credentialFor(provider);
    if (credential == null) return; // cancelled
    await _repo.signInWithCredential(credential);
  });

  /// Creates the profile for a signed-in user who just picked a role.
  Future<bool> completeProfile(UserRole role) => _run(() async {
    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) throw const AppException('Please sign in again.');
    final email = user.email ?? '';
    final shownName = user.displayName?.trim() ?? '';
    final name = shownName.isNotEmpty
        ? shownName
        : (email.isNotEmpty ? email.split('@').first : 'New user');
    await _repo.createProfile(
      uid: user.uid,
      name: name,
      email: email,
      role: role,
      photoUrl: user.photoURL,
    );
    await _sendWelcome(role);
  });

  Future<void> _sendWelcome(UserRole role) async {
    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) return;
    final isOwner = role == UserRole.owner;
    await InAppNotifier.send(
      ref.read(firestoreProvider),
      recipientId: user.uid,
      type: 'welcome',
      category: 'news',
      title: 'Welcome to Rentr',
      body: isOwner
          ? 'Choose a plan and add your first boarding house to get started.'
          : 'Browse boarding houses and save the ones you like.',
      link: isOwner ? RouteNames.ownerHome : RouteNames.guestHome,
    );
  }

  Future<bool> sendPasswordReset(String email) =>
      _run(() => _repo.sendPasswordReset(email));

  Future<void> signOut() async {
    await NotificationService.unregisterCurrentUser();
    await ref.read(socialSignInServiceProvider).signOut();
    await _repo.signOut();
    ref.read(selectedHouseIdProvider.notifier).state = null;
    ref.read(paywallDismissedProvider.notifier).state = false;
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

/// Call inside build(): shows a snackbar when an auth action fails.
void listenForAuthErrors(BuildContext context, WidgetRef ref) {
  ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
    if (next is AsyncError<void>) {
      context.showError(ErrorMapper.message(next.error));
    }
  });
}
