import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';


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

    // 1. Personal Notifications
    final Stream<List<ProviderNotification>> personalStream = _firestore
        .collection('notifications')
        .where('userId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              try {
                return ProviderNotification.fromFeedSnapshot(doc);
              } catch (e) {
                return null;
              }
            }).whereType<ProviderNotification>().toList());

    // 2. Broadcast Notifications (Admin)
    final Stream<List<ProviderNotification>> broadcastStream = _firestore
        .collection('admin_notifications')
        .where('target', arrayContainsAny: ['providers', 'all'])
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              try {
                // Force isRead=true for broadcasts as providers can't write to this collection
                return ProviderNotification.fromFeedSnapshot(doc).copyWith(isRead: true);
              } catch (e) {
                return null;
              }
            }).whereType<ProviderNotification>().toList());

    // 3. Merge and Sort
    return Rx.combineLatest2<List<ProviderNotification>, List<ProviderNotification>, List<ProviderNotification>>(
      personalStream,
      broadcastStream,
      (personal, broadcast) {
        final combined = [...personal, ...broadcast];
        combined.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return combined.take(limit).toList();
      },
    );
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
          .collection('notifications')
          .where('userId', isEqualTo: providerId)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();
    } catch (error, stackTrace) {
      debugPrint('ProviderNotificationService: refreshLatest failed - $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }


}
