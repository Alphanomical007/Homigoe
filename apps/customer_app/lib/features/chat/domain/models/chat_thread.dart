import 'package:cloud_firestore/cloud_firestore.dart';

class ChatThread {
  final String id;
  final String userId;
  final String providerId;
  final String serviceId;
  final String serviceName;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final String? providerImageUrl;
  final String? providerName;

  const ChatThread({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.serviceId,
    required this.serviceName,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    this.providerImageUrl,
    this.providerName,
  });

  /// Create a copy of this ChatThread with optional field replacements
  ChatThread copyWith({
    String? id,
    String? userId,
    String? providerId,
    String? serviceId,
    String? serviceName,
    String? lastMessage,
    DateTime? lastMessageTime,
    int? unreadCount,
    String? providerImageUrl,
    String? providerName,
  }) {
    return ChatThread(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      providerId: providerId ?? this.providerId,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      providerImageUrl: providerImageUrl ?? this.providerImageUrl,
      providerName: providerName ?? this.providerName,
    );
  }

  /// Convert Firestore document to ChatThread model
  factory ChatThread.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatThread(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      providerId: data['providerId'] as String? ?? '',
      serviceId: (data['serviceId'] ?? data['serviceCategoryKey']) as String? ?? '',
      serviceName: data['serviceName'] as String? ?? '',
      lastMessage: data['lastMessage'] as String? ?? '',
      lastMessageTime: (data['lastMessageTime'] as Timestamp?)?.toDate() ?? 
          (data['updatedAt'] as Timestamp?)?.toDate() ?? 
          DateTime.now(),
      unreadCount: data['unreadCount'] as int? ?? 0,
      providerImageUrl: (data['providerImageUrl'] ?? data['providerPhoto']) as String?,
      providerName: data['providerName'] as String?,
    );
  }

  /// Convert ChatThread model to Firestore document format
  Map<String, dynamic> toFirestore() {
    final map = <String, dynamic>{
      'userId': userId,
      'providerId': providerId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'lastMessage': lastMessage,
      'lastMessageTime': Timestamp.fromDate(lastMessageTime),
      'unreadCount': unreadCount,
      'providerName': providerName,
    };
    
    // Only include optional fields if they're not null
    if (providerImageUrl != null) {
      map['providerImageUrl'] = providerImageUrl!;
    }
    
    return map;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatThread &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          providerId == other.providerId &&
          serviceId == other.serviceId &&
          serviceName == other.serviceName &&
          lastMessage == other.lastMessage &&
          lastMessageTime == other.lastMessageTime &&
          unreadCount == other.unreadCount &&
          providerImageUrl == other.providerImageUrl &&
          providerName == other.providerName;

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      providerId.hashCode ^
      serviceId.hashCode ^
      serviceName.hashCode ^
      lastMessage.hashCode ^
      lastMessageTime.hashCode ^
      unreadCount.hashCode ^
      providerImageUrl.hashCode ^
      providerName.hashCode;
}
