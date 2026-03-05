import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';


import '../../features/jobs/data/services/job_firestore_service.dart';
import '../../features/jobs/presentation/pages/active_job_details_screen.dart';
import '../../features/jobs/domain/models/provider_job.dart';
import '../navigation/app_navigator.dart';
import '../navigation/app_routes.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel _androidChannel = AndroidNotificationChannel(
  'job_alerts_channel',
  'Job Alerts',
  description: 'Notifications for new job assignments',
  importance: Importance.high,
);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await PushNotificationService.instance.handleBackgroundMessage(message);
}

/// Handles Firebase Cloud Messaging orchestration and notification routing.
class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final Set<String> _handledMessageIds = <String>{};
  final Set<String> _deliveredMessageIds = <String>{};

  GlobalKey<NavigatorState>? _navigatorKey;
  RemoteMessage? _pendingInitialMessage;

  StreamSubscription<String>? _tokenRefreshSubscription;
  bool _initialized = false;

  String? _activeProviderId;
  String? _lastUploadedToken;
  String? _lastNavigatedJobId;

  /// Sets up messaging listeners, permissions, background handlers and local notifications.
  Future<void> initialize({required GlobalKey<NavigatorState> navigatorKey}) async {
    _navigatorKey = navigatorKey;

    // The current notification stack relies on platform channels/background handlers that are not
    // supported on Flutter web in the same way as mobile/desktop. Skipping prevents the app from
    // terminating during startup when running `flutter run -d chrome/edge`.
    if (kIsWeb) {
      debugPrint('PushNotificationService: Web detected, skipping initialization');
      _initialized = true;
      return;
    }

    if (_initialized) {
      _processPendingInitialMessage();
      return;
    }

    await _configureLocalNotifications();
    await _requestPermissions();

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen(_handleTokenRefresh);

    _pendingInitialMessage = await _messaging.getInitialMessage();
    _initialized = true;
    _processPendingInitialMessage();
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
  }

  /// Updates the currently authenticated provider to ensure token sync.
  void updateActiveProvider(String providerId) {
    if (providerId.isEmpty) {
      return;
    }
    if (_activeProviderId == providerId && _lastUploadedToken != null) {
      return;
    }
    _activeProviderId = providerId;
    _syncFcmToken();
  }

  /// Displays a local notification for background/data-only messages.
  Future<void> handleBackgroundMessage(RemoteMessage message) async {
    await _showLocalNotification(message);
  }

  Future<void> _configureLocalNotifications() async {
    const InitializationSettings initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final String? payload = response.payload;
        if (payload == null || payload.isEmpty) {
          return;
        }
        try {
          final Map<String, dynamic> data = jsonDecode(payload) as Map<String, dynamic>;
          final String? jobId = data['jobId'] as String?;
          final String? messageId = data['messageId'] as String?;
          if (messageId != null) {
            _handledMessageIds.add(messageId);
          }
          if (jobId != null) {
            _navigateToJob(jobId);
          }
        } catch (error, stackTrace) {
          debugPrint('Failed to process notification payload: $error');
          debugPrintStack(stackTrace: stackTrace);
        }
      },
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);
  }

  Future<void> _requestPermissions() async {
    final NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('PushNotificationService: FCM permissions denied by user');
    } else {
      if (kIsWeb) {
        // Topic messaging (and the default service worker flow) is not supported
        // in the flutterfire messaging plugin for web.
        debugPrint('PushNotificationService: Skipping topic subscription on web');
        return;
      }
      await _messaging.subscribeToTopic('providers');
      debugPrint('PushNotificationService: Subscribed to topic "providers"');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    // Present a notification when the app is in the foreground so providers don't miss the alert.
    await _showLocalNotification(message);
  }

  Future<void> _handleNotificationTap(RemoteMessage message) async {
    final String? messageId = message.messageId;
    if (messageId != null && !_handledMessageIds.add(messageId)) {
      return;
    }
    final String? jobId = _extractJobId(message.data);
    if (jobId == null) {
      return;
    }
    await _navigateToJob(jobId);
  }

  void _processPendingInitialMessage() {
    final RemoteMessage? message = _pendingInitialMessage;
    if (message == null) {
      return;
    }
    _pendingInitialMessage = null;
    _handleNotificationTap(message);
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final String? jobId = _extractJobId(message.data);
    if (jobId == null) {
      return;
    }

    final String messageId = message.messageId ?? '${DateTime.now().millisecondsSinceEpoch}';
    if (!_deliveredMessageIds.add(messageId) && message.sentTime == null) {
      // Prevent duplicate notifications for the same message when already delivered.
      return;
    }

    final RemoteNotification? notification = message.notification;
    final AndroidNotification? android = notification?.android;

    final NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannel.id,
        _androidChannel.name,
        channelDescription: _androidChannel.description,
        importance: Importance.high,
        priority: Priority.high,
        icon: android?.smallIcon ?? '@mipmap/ic_launcher',
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final String payload = jsonEncode(<String, String>{
      'jobId': jobId,
      'messageId': messageId,
    });

    await flutterLocalNotificationsPlugin.show(
      messageId.hashCode,
      notification?.title ?? 'New job available',
      notification?.body ?? 'Tap to view job details',
      details,
      payload: payload,
    );
  }

  String? _extractJobId(Map<String, dynamic> data) {
    if (data.containsKey('jobId')) {
      final Object? value = data['jobId'];
      return value?.toString();
    }
    if (data.containsKey('job_id')) {
      final Object? value = data['job_id'];
      return value?.toString();
    }
    return null;
  }

  Future<void> _navigateToJob(String jobId) async {
    if (_lastNavigatedJobId == jobId) {
      return;
    }

    final NavigatorState? navigator = await _waitForNavigator();
    if (navigator == null || !navigator.mounted) {
      return;
    }

    try {
      final ProviderJob? job = await JobFirestoreService().getJobById(jobId);
      if (job == null) {
        debugPrint('PushNotificationService: Job $jobId not found for navigation');
        return;
      }

      _lastNavigatedJobId = jobId;
      navigator.push(AppRoutes.slide<void>(
        ActiveJobDetailsScreen(job: job),
        settings: RouteSettings(name: 'job-details/$jobId'),
      )).whenComplete(() {
        if (_lastNavigatedJobId == jobId) {
          _lastNavigatedJobId = null;
        }
      });
    } catch (error, stackTrace) {
      debugPrint('PushNotificationService: Failed to navigate to job $jobId - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<NavigatorState?> _waitForNavigator({int attempt = 0}) async {
    final NavigatorState? navigator = _navigatorKey?.currentState ?? AppNavigator.state;
    if (navigator != null) {
      return navigator;
    }
    if (attempt > 10) {
      return null;
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _waitForNavigator(attempt: attempt + 1);
  }

  Future<void> _handleTokenRefresh(String token) async {
    await _uploadToken(token);
  }

  Future<void> _syncFcmToken() async {
    if (kIsWeb) {
      return;
    }
    try {
      final String? token = await _messaging.getToken();
      if (token == null) {
        return;
      }
      await _uploadToken(token);
    } catch (e) {
      debugPrint('PushNotificationService: FCM token sync failed - $e');
    }
  }


  Future<void> _uploadToken(String token) async {
    final String? providerId = _activeProviderId;
    if (providerId == null || providerId.isEmpty) {
      return;
    }
    if (_lastUploadedToken == token) {
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('providers').doc(providerId).set(
        <String, Object?>{
          'fcmTokens': FieldValue.arrayUnion(<String>[token]),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      _lastUploadedToken = token;
    } catch (error, stackTrace) {
      debugPrint('PushNotificationService: Failed to sync FCM token - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
