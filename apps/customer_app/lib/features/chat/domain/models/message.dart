import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool read;
  final String? imageUrl;

  const Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.read,
    this.imageUrl,
  });

  /// Create a copy of this Message with optional field replacements
  Message copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? senderName,
    String? text,
    DateTime? timestamp,
    bool? read,
    String? imageUrl,
  }) {
    return Message(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      read: read ?? this.read,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  /// Convert Firestore document to Message model
  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Message(
      id: doc.id,
      chatId: data['chatId'] as String? ?? '',
      senderId: data['senderId'] as String? ?? '',
      senderName: data['senderName'] as String? ?? '',
      text: data['text'] as String? ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      read: data['read'] as bool? ?? false,
      imageUrl: data['imageUrl'] as String?,
    );
  }

  /// Convert Message model to Firestore document format
  Map<String, dynamic> toFirestore() {
    final map = <String, dynamic>{
      'chatId': chatId,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'read': read,
    };
    
    // Only include optional fields if they're not null
    if (imageUrl != null) {
      map['imageUrl'] = imageUrl!;
    }
    
    return map;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Message &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          chatId == other.chatId &&
          senderId == other.senderId &&
          senderName == other.senderName &&
          text == other.text &&
          timestamp == other.timestamp &&
          read == other.read &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode =>
      id.hashCode ^
      chatId.hashCode ^
      senderId.hashCode ^
      senderName.hashCode ^
      text.hashCode ^
      timestamp.hashCode ^
      read.hashCode ^
      imageUrl.hashCode;
}
