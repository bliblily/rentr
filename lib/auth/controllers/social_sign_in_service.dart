import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:rentr/core/core.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

enum SocialProvider { google, apple }

/// Gets a Firebase credential from Google or Apple. Returns null if the user cancels.
/// Facebook is not set up yet.
class SocialSignInService {
  SocialSignInService({GoogleSignIn? googleSignIn}) : _google = googleSignIn ?? GoogleSignIn();

  final GoogleSignIn _google;

  /// Apple sign-in is offered on iOS and macOS only.
  static bool get appleAvailable =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS);

  Future<AuthCredential?> credentialFor(SocialProvider provider) => switch (provider) {
        SocialProvider.google => _googleCredential(),
        SocialProvider.apple => _appleCredential(),
      };

  Future<AuthCredential?> _googleCredential() async {
    final account = await _google.signIn();
    if (account == null) return null;
    final auth = await account.authentication;
    return GoogleAuthProvider.credential(accessToken: auth.accessToken, idToken: auth.idToken);
  }

  Future<AuthCredential?> _appleCredential() async {
    final rawNonce = _randomNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
    try {
      final apple = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: hashedNonce,
      );
      final token = apple.identityToken;
      if (token == null) throw const AppException('Apple sign-in failed. Please try again.');
      return OAuthProvider('apple.com').credential(
        idToken: token,
        rawNonce: rawNonce,
        accessToken: apple.authorizationCode,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      rethrow;
    }
  }

  static String _randomNonce([int length = 32]) {
    const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Clears the Google account choice so the next sign-in shows the picker.
  Future<void> signOut() async {
    try {
      await _google.signOut();
    } catch (_) {}
  }
}
