import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

import 'repository_providers.dart';

/// Firebase Auth user (null when signed out).
final authStateProvider =
    StreamProvider<User?>((ref) => ref.watch(authRepositoryProvider).authStateChanges());

final currentUserIdProvider = Provider<String?>((ref) => ref.watch(authStateProvider).valueOrNull?.uid);

/// Profile document of the signed-in user. Null value = signed out, or
/// signed in but no profile yet (new social user choosing a role).
final appUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

final currentRoleProvider = Provider<UserRole?>((ref) => ref.watch(appUserProvider).valueOrNull?.role);

/// Set to true by the auth controller while it creates an account, so the app does
/// not flash the role-selection screen before the profile document exists.
final registeringProvider = StateProvider<bool>((ref) => false);

enum AuthStatus { loading, signedOut, needsProfile, ready }

final authStatusProvider = Provider<AuthStatus>((ref) {
  final auth = ref.watch(authStateProvider);
  if (auth.isLoading) return AuthStatus.loading;
  if (auth.valueOrNull == null) return AuthStatus.signedOut;
  final user = ref.watch(appUserProvider);
  if (user.isLoading || ref.watch(registeringProvider)) return AuthStatus.loading;
  return user.valueOrNull == null ? AuthStatus.needsProfile : AuthStatus.ready;
});
