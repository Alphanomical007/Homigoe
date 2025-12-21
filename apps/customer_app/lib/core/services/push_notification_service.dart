import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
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
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageOpenedSubscription;
  String? _currentUserId;
  bool _initialised = false;
  void Function(String? payload)? _onNotificationTap;

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
    'homigoe_customer_notifications', // id
    'Homigoe Notifications', // title
    description: 'Important updates and alerts from Homigoe', // description
    importance: Importance.high,
  );

  /// Requests notification permissions (where required) and configures
  /// foreground notification presentation so alerts surface while the app is
  /// active. Safe to call multiple times; subsequent calls are ignored once the
  /// service is initialised.
  Future<void> initialize() async {
    if (_initialised) {
      return;
    }

    try {
      // 1. Initialize Local Notifications
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // Note: iOS permissions are handled by FirebaseMessaging.requestPermission
      const DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          if (_onNotificationTap != null) {
            _onNotificationTap!(response.payload);
          } else {
            debugPrint('🔔 Notification tapped: ${response.payload}');
          }
        },
      );

      // Create Android Channel
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_androidChannel);

      // 2. Request Firebase Permissions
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
        // For iOS, we let the system handle foreground presentation if desired,
        // but for Android we use local notifications to ensure heads-up display.
        await _messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

        // SUBSCRIBE TO TOPIC
        // Note: subscribeToTopic is not supported on web clients.
        if (!kIsWeb) {
          await _messaging.subscribeToTopic('customers');
          debugPrint('✅ Subscribed to FCM topic: customers');
        }
      }

      // 3. Listen for Foreground Messages
      FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        final android = message.notification?.android;

        if (notification != null && android != null) {
          debugPrint('📨 FCM message received in foreground: '
              '${notification.title} -> ${notification.body}');
          
          _showLocalNotification(message);
        }
      });

      _messageOpenedSubscription ??=
          FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageInteraction);

      _messaging.getInitialMessage().then(_handleMessageInteraction);

      _initialised = true;
    } catch (error, stackTrace) {
      debugPrint('❌ Failed to initialise push notifications: $error');
      debugPrint('$stackTrace');
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification == null || android == null) return;

    try {
      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel.id,
            _androidChannel.name,
            channelDescription: _androidChannel.description,
            icon: android.smallIcon ?? '@mipmap/ic_launcher',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    } catch (e) {
      debugPrint('❌ Failed to show local notification: $e');
    }
  }

  void _handleMessageInteraction(RemoteMessage? message) {
    if (message == null) return;
    final payload = message.data.isEmpty ? null : jsonEncode(message.data);

    if (_onNotificationTap != null) {
      _onNotificationTap!(payload);
    } else {
      debugPrint('🔔 Notification opened with payload: $payload');
    }
  }

  /// Provides a callback that runs whenever the user taps a notification we
  /// surfaced while the app was in the foreground/background.
  void registerOnNotificationTap(
      void Function(String? payload) handler) {
    _onNotificationTap = handler;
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
    _messageOpenedSubscription?.cancel();
  }
}

final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  final service = PushNotificationService();
  ref.onDispose(service.dispose);
  return service;
});
