import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../main.dart' show kDemoMode;
import '../../domain/models/notification_inbox_summary.dart';
import '../../domain/models/provider_notification.dart';

/// Repository wrapper for provider notifications (feed + inbox summary).
class ProviderNotificationService {
  ProviderNotificationService._() {
    if (kDemoMode) {
      _demoNotifications = _buildDemoNotifications();
      _demoFeedController = StreamController<List<ProviderNotification>>.broadcast(
        onListen: _emitDemoFeedSnapshot,
      );
      _demoInboxController = StreamController<NotificationInboxSummary?>.broadcast(
        onListen: _emitDemoInboxSnapshot,
      );
    }
  }

  static final ProviderNotificationService _instance = ProviderNotificationService._();
  factory ProviderNotificationService() => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late final StreamController<List<ProviderNotification>> _demoFeedController;
  late final StreamController<NotificationInboxSummary?> _demoInboxController;
  List<ProviderNotification> _demoNotifications = const <ProviderNotification>[];

  /// Stream ordered feed items for a provider.
  Stream<List<ProviderNotification>> watchNotificationFeed(
    String providerId, {
    int limit = 20,
  }) {
    if (kDemoMode) {
      _emitDemoFeedSnapshot();
      return _demoFeedController.stream;
    }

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
    if (kDemoMode) {
      _emitDemoInboxSnapshot();
      return _demoInboxController.stream;
    }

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

    if (kDemoMode) {
      _demoNotifications = _demoNotifications
          .map((ProviderNotification item) =>
              item.id == notificationId ? item.copyWith(isRead: true, readAt: DateTime.now()) : item)
          .toList(growable: false);
      _emitDemoFeedSnapshot();
      _emitDemoInboxSnapshot();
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

    if (kDemoMode) {
      _demoNotifications = _demoNotifications
          .map((ProviderNotification item) => item.copyWith(isRead: true, readAt: DateTime.now()))
          .toList(growable: false);
      _emitDemoFeedSnapshot();
      _emitDemoInboxSnapshot();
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

    if (kDemoMode) {
      _emitDemoFeedSnapshot();
      _emitDemoInboxSnapshot();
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

  // ---------------------------------------------------------------------------
  // Demo-mode helpers
  // ---------------------------------------------------------------------------

  void _emitDemoFeedSnapshot() {
    if (!kDemoMode || !_demoFeedController.hasListener) {
      return;
    }
    _demoFeedController.add(List<ProviderNotification>.unmodifiable(_demoNotifications));
  }

  void _emitDemoInboxSnapshot() {
    if (!kDemoMode || !_demoInboxController.hasListener) {
      return;
    }
    final NotificationInboxSummary summary = NotificationInboxSummary(
      unreadCount: _demoNotifications.where((ProviderNotification item) => item.isUnread).length,
      lastNotificationId: _demoNotifications.isEmpty ? null : _demoNotifications.first.id,
      lastNotificationTitle: _demoNotifications.isEmpty ? null : _demoNotifications.first.title,
      lastNotificationAt: _demoNotifications.isEmpty ? null : _demoNotifications.first.createdAt,
      updatedAt: DateTime.now(),
    );
    _demoInboxController.add(summary);
  }

  List<ProviderNotification> _buildDemoNotifications() {
    final DateTime now = DateTime.now();
    return <ProviderNotification>[
      ProviderNotification(
        id: 'demo-notification-1',
        type: 'order_update',
        title: 'New booking confirmed',
        body: 'You have been assigned to the Home Cleaning job for Sarah at 4:00 PM.',
        createdAt: now.subtract(const Duration(minutes: 12)),
        metadata: const <String, dynamic>{'orderId': 'seed-order-1'},
      ),
      ProviderNotification(
        id: 'demo-notification-2',
        type: 'payout_update',
        title: 'Payout processed',
        body: '₹4,850 has been initiated to your bank account. It should arrive within 2 business days.',
        createdAt: now.subtract(const Duration(hours: 5)),
        isRead: true,
        readAt: now.subtract(const Duration(hours: 4, minutes: 45)),
      ),
      ProviderNotification(
        id: 'demo-notification-3',
        type: 'system_alert',
        title: 'Action required: Update documents',
        body: 'Your professional license will expire soon. Upload a renewed copy to continue receiving jobs.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
    ];
  }
}
