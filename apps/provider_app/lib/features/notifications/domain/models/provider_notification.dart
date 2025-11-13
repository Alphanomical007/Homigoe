import 'package:cloud_firestore/cloud_firestore.dart';

/// Immutable view model for provider-facing notifications stored in Firestore.
class ProviderNotification {
  const ProviderNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.metadata = const <String, dynamic>{},
    this.channels = const <String, bool>{},
    this.isRead = false,
    this.readAt,
    this.updatedAt,
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic> metadata;
  final Map<String, bool> channels;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final DateTime? updatedAt;

  bool get isUnread => !isRead;
  String? get deepLink => metadata['deepLink'] as String?;
  String? get orderId => metadata['orderId'] as String?;

  ProviderNotification copyWith({
    String? id,
    String? type,
    String? title,
    String? body,
    Map<String, dynamic>? metadata,
    Map<String, bool>? channels,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
    DateTime? updatedAt,
  }) {
    return ProviderNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      metadata: metadata ?? this.metadata,
      channels: channels ?? this.channels,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ProviderNotification.fromFeedSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final Map<String, dynamic>? data = snapshot.data();
    if (data == null) {
      throw StateError('Notification feed item ${snapshot.id} has no data');
    }

    final Map<String, dynamic> metadata =
        Map<String, dynamic>.from(data['metadata'] as Map<String, dynamic>? ?? const <String, dynamic>{});
    final Map<String, bool> channels = Map<String, bool>.fromEntries(
      (data['channels'] as Map<String, dynamic>? ?? const <String, dynamic>{})
          .entries
          .map((MapEntry<String, dynamic> entry) => MapEntry<String, bool>(entry.key, entry.value == true)),
    );

    return ProviderNotification(
      id: snapshot.id,
      type: data['type'] as String? ?? 'system_alert',
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      metadata: metadata,
      channels: channels,
      isRead: data['isRead'] as bool? ?? false,
      createdAt: _parseDate(data['createdAt']) ?? DateTime.now(),
      readAt: _parseDate(data['readAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
