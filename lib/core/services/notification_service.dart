import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Registers FCM tokens and routes push taps to the in-app inbox.
abstract final class NotificationService {
  static const _webVapidKey =
      'BO_6YCR5qYokduW3CL8btrP1lSB0Yo4PcZZxqYgtgliwSAsaVWX9ZG4iWR9W2PFIABLqmnz5i6VrjwsLZjedYrs';

  static Future<void>? _initialization;
  static bool _supported = false;
  static String? _activeUid;
  static String? _token;
  static String? _registeredUid;
  static String? _registeredToken;
  static bool _pendingOpen = false;
  static VoidCallback? _openHandler;

  static Future<void> initialize() => _initialization ??= _initialize();

  static Future<void> _initialize() async {
    _supported = await FirebaseMessaging.instance.isSupported();
    if (!_supported) return;

    FirebaseMessaging.onMessage.listen(_showForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _openInbox());
    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      _token = token;
      final uid = _activeUid;
      if (uid != null) unawaited(registerUser(uid));
    });

    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    if (_isPermissionGranted(settings.authorizationStatus)) {
      _token = await FirebaseMessaging.instance.getToken(
        vapidKey: kIsWeb ? _webVapidKey : null,
      );
    }

    FirebaseAuth.instance.authStateChanges().listen((user) {
      _activeUid = user?.uid;
      if (user == null) {
        _registeredUid = null;
        _registeredToken = null;
      } else {
        unawaited(registerUser(user.uid));
      }
    });

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) _openInbox();
  }

  static Future<bool> enablePush() async {
    await initialize();
    if (!_supported) return false;
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (!_isPermissionGranted(settings.authorizationStatus)) return false;
      _token = await FirebaseMessaging.instance.getToken(
        vapidKey: kIsWeb ? _webVapidKey : null,
      );
      final uid = _activeUid ?? FirebaseAuth.instance.currentUser?.uid;
      if (uid == null || _token == null) return false;
      await registerUser(uid);
      return true;
    } on FirebaseException catch (error) {
      debugPrint('Could not enable push notifications: ${error.code}');
      return false;
    }
  }

  static void setOpenHandler(VoidCallback handler) {
    _openHandler = handler;
    if (_pendingOpen) {
      _pendingOpen = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => handler());
    }
  }

  static Future<void> registerUser(String uid) async {
    _activeUid = uid;
    if (!_supported || _token == null) return;
    if (_registeredUid == uid && _registeredToken == _token) return;

    final token = _token!;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
      });
      _registeredUid = uid;
      _registeredToken = token;
    } on FirebaseException catch (error) {
      debugPrint('Could not register push token: ${error.code}');
    }
  }

  static Future<void> unregisterCurrentUser() async {
    final uid = _activeUid;
    final token = _token;
    if (uid != null && token != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'fcmTokens': FieldValue.arrayRemove([token]),
        });
      } on FirebaseException catch (error) {
        debugPrint('Could not unregister push token: ${error.code}');
      }
    }
    _activeUid = null;
    _registeredUid = null;
    _registeredToken = null;
  }

  static void _showForegroundMessage(RemoteMessage message) {
    final title = message.notification?.title ?? 'Rentr update';
    final body = message.notification?.body ?? '';
    rootScaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(body.isEmpty ? title : '$title\n$body'),
          action: const SnackBarAction(label: 'View', onPressed: _openInbox),
        ),
      );
  }

  static void _openInbox() {
    final handler = _openHandler;
    if (handler == null) {
      _pendingOpen = true;
    } else {
      handler();
    }
  }

  static bool _isPermissionGranted(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;
}
