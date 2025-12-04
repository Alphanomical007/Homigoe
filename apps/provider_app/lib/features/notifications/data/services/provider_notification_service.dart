import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';


import '../../domain/models/notification_inbox_summary.dart';
import '../../domain/models/provider_notification.dart';

/// Repository wrapper for provider notifications (feed + inbox summary).
class ProviderNotificationService {
  ProviderNotificationService._();

  static final ProviderNotificationService _instance = ProviderNotificationService._();
  factory ProviderNotificationService() => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;



  /// Stream ordered feed items for a provider.
  Stream<List<ProviderNotification>> watchNotificationFeed(
    String providerId, {
    int limit = 20,
  }) {


    if (providerId.isEmpty) {
      return const Stream<List<ProviderNotification>>.empty();
    }

    final Query<Map<String, dynamic>> baseQuery = _firestore
        .collection('notificationFeeds')
        .doc(providerId)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .limit(limit.clamp(1, 50));

    return baseQuery.snapshots().map((QuerySnapshot<Map<String, dynamic>> snapshot) {
      return snapshot.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
        try {
          return ProviderNotification.fromFeedSnapshot(doc);
        } catch (error, stackTrace) {
          debugPrint('ProviderNotificationService: failed to parse feed item ${doc.id} - $error');
          debugPrintStack(stackTrace: stackTrace);
          return null;
        }
      }).whereType<ProviderNotification>().toList(growable: false);
    });
  }

  /// Stream notification inbox summary document.
  Stream<NotificationInboxSummary?> watchInboxSummary(String providerId) {


    if (providerId.isEmpty) {
      return const Stream<NotificationInboxSummary?>.empty();
    }

    final DocumentReference<Map<String, dynamic>> docRef =
        _firestore.collection('notificationInbox').doc(providerId);

    return docRef.snapshots().map(
      (DocumentSnapshot<Map<String, dynamic>> snapshot) =>
          snapshot.exists ? NotificationInboxSummary.fromDocument(snapshot) : null,
    );
  }

  /// Mark a single notification as read.
  Future<void> markAsRead(String notificationId) async {
    if (notificationId.isEmpty) {
      return;
    }



    try {
      await _firestore.collection('notifications').doc(notificationId).set(
        <String, Object?>{
          'isRead': true,
          'readAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (error, stackTrace) {
      debugPrint('ProviderNotificationService: markAsRead failed for $notificationId - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  /// Mark all unread notifications for the provider as read (batched up to 50 documents).
  Future<void> markAllAsRead(String providerId) async {
    if (providerId.isEmpty) {
      return;
    }



    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: providerId)
          .where('isRead', isEqualTo: false)
          .limit(50)
          .get();

      if (snapshot.docs.isEmpty) {
        return;
      }

      final WriteBatch batch = _firestore.batch();
      final Timestamp now = Timestamp.now();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs) {
        batch.update(doc.reference, <String, Object?>{
          'isRead': true,
          'readAt': now,
        });
      }
      await batch.commit();
    } catch (error, stackTrace) {
      debugPrint('ProviderNotificationService: markAllAsRead failed - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  /// Force a refresh by fetching the latest feed items once.
  Future<void> refreshLatest(String providerId) async {
    if (providerId.isEmpty) {
      return;
    }



    try {
      await _firestore
          .collection('notificationFeeds')
          .doc(providerId)
          .collection('items')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();
    } catch (error, stackTrace) {
      debugPrint('ProviderNotificationService: refreshLatest failed - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }


}
