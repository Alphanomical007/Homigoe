import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

typedef ProviderNotificationStreamFactory = Stream<QuerySnapshot<Map<String, dynamic>>> Function(
  FirebaseFirestore firestore,
  String userId,
);

typedef ProviderNotificationCallback = void Function(Map<String, dynamic> payload);

Stream<QuerySnapshot<Map<String, dynamic>>> _defaultProviderStreamFactory(
  FirebaseFirestore firestore,
  String userId,
) {
  return firestore
      .collection('notifications')
      .where('target', whereIn: <String>[userId, 'providers', 'all'])
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots();
}

/// Provider-facing notification service stub for emulator smoke tests.
class ProviderNotificationService {
  ProviderNotificationService({
    FirebaseAuth? auth,
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
    ProviderNotificationStreamFactory? streamFactory,
    this.onNotification,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _messaging = messaging ?? FirebaseMessaging.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _streamFactory = streamFactory ?? _defaultProviderStreamFactory;

  final FirebaseAuth _auth;
  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;
  final ProviderNotificationStreamFactory _streamFactory;
  final ProviderNotificationCallback? onNotification;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  Future<void> initialize() async {
    final user = _auth.currentUser;
    if (user == null) {
      debugPrint('ProviderNotificationService: skipped initialization (no user).');
      return;
    }

    await _registerToken(user.uid);
    await _listen(user.uid);
  }

  Future<void> _registerToken(String uid) async {
    try {
      final token = await _messaging.getToken();
      if (token == null || token.isEmpty) {
        debugPrint('ProviderNotificationService: no FCM token available.');
        return;
      }

      await _firestore.collection('users').doc(uid).set(
        {
          'fcmToken': token,
          'fcmTokens': FieldValue.arrayUnion(<String>[token]),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      debugPrint('ProviderNotificationService: token registered for $uid');
    } catch (error) {
      debugPrint('ProviderNotificationService: token registration failed -> $error');
    }
  }

  Future<void> _listen(String uid) async {
    await _subscription?.cancel();
    _subscription = _streamFactory(_firestore, uid).listen(
      (snapshot) {
        for (final doc in snapshot.docs) {
          final payload = doc.data();
          debugPrint('ProviderNotificationService: received notification ${doc.id}');
          onNotification?.call(payload);
        }
      },
      onError: (Object error) {
        debugPrint('ProviderNotificationService: stream error -> $error');
      },
    );
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
