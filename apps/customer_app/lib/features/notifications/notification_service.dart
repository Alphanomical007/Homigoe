import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

typedef NotificationCallback = void Function(Map<String, dynamic> payload);
typedef NotificationStreamFactory = Stream<QuerySnapshot<Map<String, dynamic>>> Function(
  FirebaseFirestore firestore,
  String userId,
);

typedef NotificationTokenProvider = Future<String?> Function();
typedef NotificationTokenWriter = Future<void> Function(String uid, String token);
typedef NotificationPayloadStream = Stream<List<Map<String, dynamic>>> Function(String uid);

Stream<QuerySnapshot<Map<String, dynamic>>> _defaultStreamFactory(
  FirebaseFirestore firestore,
  String userId,
) {
  return firestore
      .collection('notifications')
      .where('target', whereIn: <String>[userId, 'all'])
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots();
}

/// Minimal notification service used for emulator smoke tests.
class NotificationService {
  NotificationService({
    FirebaseAuth? auth,
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
    NotificationStreamFactory? streamFactory,
    NotificationTokenProvider? tokenProvider,
    NotificationTokenWriter? tokenWriter,
    NotificationPayloadStream? payloadStream,
    this.onNotification,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _messaging = messaging ?? FirebaseMessaging.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _streamFactory = streamFactory ?? _defaultStreamFactory,
        _overrideTokenProvider = tokenProvider,
        _overrideTokenWriter = tokenWriter,
        _payloadStream = payloadStream;

  final FirebaseAuth _auth;
  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;
  final NotificationStreamFactory _streamFactory;
  final NotificationCallback? onNotification;
  final NotificationTokenProvider? _overrideTokenProvider;
  final NotificationTokenWriter? _overrideTokenWriter;
  final NotificationPayloadStream? _payloadStream;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  StreamSubscription<List<Map<String, dynamic>>>? _payloadSubscription;

  /// Initializes token registration and begins listening for broadcasts.
  Future<void> initialize() async {
    final user = _auth.currentUser;
    if (user == null) {
      debugPrint('NotificationService: skipped initialization (no user).');
      return;
    }

    await _registerToken(user.uid);
    await _listenForNotifications(user.uid);
  }

  Future<void> _registerToken(String uid) async {
    try {
      final token = await (_overrideTokenProvider?.call() ?? _messaging.getToken());
      if (token == null || token.isEmpty) {
        debugPrint('NotificationService: no FCM token available.');
        return;
      }

      if (_overrideTokenWriter != null) {
        await _overrideTokenWriter(uid, token);
      } else {
        await _firestore.collection('users').doc(uid).set(
          {
            'fcmToken': token,
            'fcmTokens': FieldValue.arrayUnion(<String>[token]),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }

      debugPrint('NotificationService: token registered for $uid');
    } catch (error) {
      debugPrint('NotificationService: token registration failed -> $error');
    }
  }

  Future<void> _listenForNotifications(String uid) async {
    await _subscription?.cancel();
    await _payloadSubscription?.cancel();

    if (_payloadStream != null) {
      _payloadSubscription = _payloadStream(uid).listen(
        (payloads) {
          for (final payload in payloads) {
            debugPrint('NotificationService: received notification payload stub');
            onNotification?.call(payload);
          }
        },
        onError: (Object error) {
          debugPrint('NotificationService: payload stream error -> $error');
        },
      );
      return;
    }

    _subscription = _streamFactory(_firestore, uid).listen(
      (snapshot) {
        for (final doc in snapshot.docs) {
          final payload = doc.data();
          debugPrint('NotificationService: received notification ${doc.id}');
          onNotification?.call(payload);
        }
      },
      onError: (Object error) {
        debugPrint('NotificationService: stream error -> $error');
      },
    );
  }

  /// Cleans up the Firestore listener.
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    await _payloadSubscription?.cancel();
    _payloadSubscription = null;
  }
}
