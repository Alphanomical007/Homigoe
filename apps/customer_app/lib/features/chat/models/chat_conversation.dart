import 'package:cloud_firestore/cloud_firestore.dart';

/// Chat conversation model for organizing messages between customer and provider
class ChatConversation {
  final String id;
  final String bookingId;
  final String customerId;
  final String customerName;
  final String providerId;
  final String providerName;
  final String? providerPhoto;
  final double? providerRating;
  final String serviceName;
  final DateTime createdAt;
  final DateTime lastMessageAt;
  final String lastMessage;
  final String lastMessageSenderId;
  final int unreadCount;
  final bool isActive;

  ChatConversation({
    required this.id,
    required this.bookingId,
    required this.customerId,
    required this.customerName,
    required this.providerId,
    required this.providerName,
    this.providerPhoto,
    this.providerRating,
    required this.serviceName,
    required this.createdAt,
    required this.lastMessageAt,
    required this.lastMessage,
    required this.lastMessageSenderId,
    this.unreadCount = 0,
    this.isActive = true,
  });

  /// Create ChatConversation from Firestore document
  factory ChatConversation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return ChatConversation(
      id: doc.id,
      bookingId: data['bookingId'] ?? '',
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      providerId: data['providerId'] ?? '',
      providerName: data['providerName'] ?? '',
      providerPhoto: data['providerPhoto'],
      providerRating: (data['providerRating'] as num?)?.toDouble(),
      serviceName: data['serviceName'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastMessageAt: (data['lastMessageAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastMessage: data['lastMessage'] ?? '',
      lastMessageSenderId: data['lastMessageSenderId'] ?? '',
      unreadCount: data['unreadCount'] ?? 0,
      isActive: data['isActive'] ?? true,
    );
  }

  /// Convert ChatConversation to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'bookingId': bookingId,
      'customerId': customerId,
      'customerName': customerName,
      'providerId': providerId,
      'providerName': providerName,
      'providerPhoto': providerPhoto,
      'providerRating': providerRating,
      'serviceName': serviceName,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastMessageAt': Timestamp.fromDate(lastMessageAt),
      'lastMessage': lastMessage,
      'lastMessageSenderId': lastMessageSenderId,
      'unreadCount': unreadCount,
      'isActive': isActive,
    };
  }

  /// Create a copy with updated fields
  ChatConversation copyWith({
    String? id,
    String? bookingId,
    String? customerId,
    String? customerName,
    String? providerId,
    String? providerName,
    String? providerPhoto,
    double? providerRating,
    String? serviceName,
    DateTime? createdAt,
    DateTime? lastMessageAt,
    String? lastMessage,
    String? lastMessageSenderId,
    int? unreadCount,
    bool? isActive,
  }) {
    return ChatConversation(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      providerPhoto: providerPhoto ?? this.providerPhoto,
      providerRating: providerRating ?? this.providerRating,
      serviceName: serviceName ?? this.serviceName,
      createdAt: createdAt ?? this.createdAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      unreadCount: unreadCount ?? this.unreadCount,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Get formatted provider rating with star
  String get formattedRating {
    if (providerRating == null) return '';
    return '⭐ ${providerRating!.toStringAsFixed(1)}';
  }

  /// Get conversation ID for Firestore collection
  static String getConversationId(String customerId, String providerId, String bookingId) {
    return '${customerId}_${providerId}_$bookingId';
  }

  /// Get messages collection reference for this conversation
  String get messagesCollectionPath => 'chats/$id/messages';
}