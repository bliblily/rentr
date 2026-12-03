import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../constants/app_strings.dart';
import 'app_exception.dart';

/// Turns any thrown error into a message safe to show to the user.
abstract final class ErrorMapper {
  static String message(Object error) {
    if (error is AppException) return error.message;
    if (error is FirebaseAuthException) return _auth(error.code);
    if (error is FirebaseException) return _firebase(error.code);
    return AppStrings.genericError;
  }

  static String _auth(String code) => switch (code) {
        'invalid-email' => 'That email address is not valid.',
        'user-disabled' => 'This account has been disabled.',
        'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Incorrect email or password.',
        'email-already-in-use' => 'An account with this email already exists.',
        'weak-password' => 'Choose a stronger password (6+ characters).',
        'too-many-requests' => 'Too many attempts. Try again later.',
        'operation-not-allowed' =>
          'This sign-in method is disabled. Enable it in the Firebase console (Authentication → Sign-in method).',
        'configuration-not-found' =>
          'Firebase Authentication is not set up for this project. Open Authentication in the Firebase console and click Get started.',
        'unauthorized-domain' =>
          'This domain is not authorized for sign-in. Add it under Authentication → Settings → Authorized domains.',
        'network-request-failed' => 'No connection. Check your internet and try again.',
        'account-exists-with-different-credential' =>
          'This email is registered with a different sign-in method.',
        _ => AppStrings.genericError,
      };

  static String _firebase(String code) => switch (code) {
        'permission-denied' => 'You do not have permission to do that.',
        'unavailable' => 'Service unavailable. Check your connection.',
        'not-found' => 'We could not find that item.',
        _ => AppStrings.genericError,
      };
}
