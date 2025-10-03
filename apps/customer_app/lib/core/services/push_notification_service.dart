import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Handles Firebase Cloud Messaging registration, permission prompts,
/// and token synchronisation with Firestore user documents.
class PushNotificationService {
  PushNotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;

  StreamSubscription<String>? _tokenSubscription;
  String? _currentUserId;
  bool _initialised = false;

  /// Requests notification permissions (where required) and configures
  /// foreground notification presentation so alerts surface while the app is
  /// active. Safe to call multiple times; subsequent calls are ignored once the
  /// service is initialised.
  Future<void> initialize() async {
    if (_initialised) {
      return;
    }

    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        provisional: false,
        sound: true,
        criticalAlert: false,
        announcement: false,
        carPlay: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('🔕 Push notifications disabled by the user.');
      } else if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        await _messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        if (notification != null) {
          debugPrint('📨 FCM message received in foreground: '
              '${notification.title} -> ${notification.body}');
        }
      });

      _initialised = true;
    } catch (error, stackTrace) {
      debugPrint('❌ Failed to initialise push notifications: $error');
      debugPrint('$stackTrace');
    }
  }

  /// Ensures the current user has a valid device token stored in Firestore so
  /// backend services (Cloud Functions) can address push notifications.
  Future<void> syncUserToken(String uid) async {
    _currentUserId = uid;
    await initialize();

    try {
      final token = await _messaging.getToken();
      if (token != null) {
        await _upsertToken(uid, token);
      }

      _tokenSubscription?.cancel();
      _tokenSubscription = _messaging.onTokenRefresh.listen((token) async {
        final userId = _currentUserId;
        if (userId == null) {
          return;
        }
        await _upsertToken(userId, token);
      });
    } catch (error, stackTrace) {
      debugPrint('❌ Failed to sync FCM token: $error');
      debugPrint('$stackTrace');
    }
  }

  /// Removes the device token from the user document and stops listening to
  /// refresh events. Called during sign out.
  Future<void> removeUserToken(String uid) async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        await _firestore.collection('users').doc(uid).set({
          'fcmTokens': FieldValue.arrayRemove(<String>[token]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (error, stackTrace) {
      debugPrint('⚠️ Failed to remove FCM token for user $uid: $error');
      debugPrint('$stackTrace');
    } finally {
      await _tokenSubscription?.cancel();
      _tokenSubscription = null;
      _currentUserId = null;
    }
  }

  Future<void> _upsertToken(String uid, String token) async {
    await _firestore.collection('users').doc(uid).set({
      'fcmTokens': FieldValue.arrayUnion(<String>[token]),
      'activeFcmToken': token,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  void dispose() {
    _tokenSubscription?.cancel();
  }
}

final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  final service = PushNotificationService();
  ref.onDispose(service.dispose);
  return service;
});
