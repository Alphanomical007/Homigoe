import 'package:cloud_firestore/cloud_firestore.dart';

/// Participants available in a job chat.
enum ChatParticipantRole {
  customer('customer'),
  provider('provider'),
  admin('admin'),
  system('system');

  const ChatParticipantRole(this.firestoreValue);
  final String firestoreValue;

  static ChatParticipantRole fromFirestore(String value) {
    return ChatParticipantRole.values.firstWhere(
      (role) => role.firestoreValue == value,
      orElse: () => ChatParticipantRole.system,
    );
  }
}

/// Types of chat messages supported in the UI.
enum MessageType {
  text,
  image,
  system,
}

/// Job-scoped chat message persisted under `/jobs/{jobId}/messages`.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.jobId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.message,
    required this.sentAt,
    this.receiverId,
    this.receiverRole,
    this.type = MessageType.text,
    this.imageUrl,
    this.metadata,
    this.readBy = const <String>[],
  });

  final String id;
  final String jobId;
  final String senderId;
  final String senderName;
  final ChatParticipantRole senderRole;
  final String? receiverId;
  final ChatParticipantRole? receiverRole;
  final String message;
  final MessageType type;
  final DateTime sentAt;
  final String? imageUrl;
  final Map<String, dynamic>? metadata;
  final List<String> readBy;

  factory ChatMessage.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return ChatMessage(
      id: snapshot.id,
      jobId: (data['jobId'] as String?) ?? '',
      senderId: (data['senderId'] as String?) ?? '',
      senderName: (data['senderName'] as String?) ?? '',
      senderRole: ChatParticipantRole.fromFirestore(
        (data['senderRole'] as String?) ?? 'system',
      ),
      receiverId: data['receiverId'] as String?,
      receiverRole: (data['receiverRole'] as String?) != null
          ? ChatParticipantRole.fromFirestore(data['receiverRole'] as String)
          : null,
      message: (data['message'] as String?) ?? '',
      type: MessageType.values.firstWhere(
        (value) => value.name == (data['type'] as String? ?? 'text'),
        orElse: () => MessageType.text,
      ),
      sentAt: (data['sentAt'] as Timestamp?)?.toDate() ??
          (data['timestamp'] as Timestamp?)?.toDate() ??
          DateTime.now(),
      imageUrl: data['imageUrl'] as String?,
      metadata: (data['metadata'] as Map<String, dynamic>?)?.cast<String, dynamic>(),
      readBy: List<String>.from(data['readBy'] ?? const <String>[]),
    );
  }

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'jobId': jobId,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole.firestoreValue,
      if (receiverId != null) 'receiverId': receiverId,
      if (receiverRole != null) 'receiverRole': receiverRole!.firestoreValue,
      'message': message,
      'type': type.name,
      'sentAt': Timestamp.fromDate(sentAt),
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (metadata != null) 'metadata': metadata,
      'readBy': readBy,
    };
  }

  ChatMessage copyWith({
    String? id,
    String? jobId,
    String? senderId,
    String? senderName,
    ChatParticipantRole? senderRole,
    String? receiverId,
    ChatParticipantRole? receiverRole,
    String? message,
    MessageType? type,
    DateTime? sentAt,
    String? imageUrl,
    Map<String, dynamic>? metadata,
    List<String>? readBy,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderRole: senderRole ?? this.senderRole,
      receiverId: receiverId ?? this.receiverId,
      receiverRole: receiverRole ?? this.receiverRole,
      message: message ?? this.message,
      type: type ?? this.type,
      sentAt: sentAt ?? this.sentAt,
      imageUrl: imageUrl ?? this.imageUrl,
      metadata: metadata ?? this.metadata,
      readBy: readBy ?? this.readBy,
    );
  }

  bool get isSystem => senderRole == ChatParticipantRole.system;

  bool isSentBy(String uid) => senderId == uid;

  bool get isImage => type == MessageType.image;

  bool get isRead => readBy.isNotEmpty;

  bool isReadBy(String uid) => readBy.contains(uid);

  DateTime get timestamp => sentAt;

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(sentAt);
    if (difference.inDays > 0) {
      return '${sentAt.day}/${sentAt.month}';
    }
    if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    }
    if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    }
    return 'Just now';
  }

  String get timeOnly {
    final hour = sentAt.hour.toString().padLeft(2, '0');
    final minute = sentAt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
