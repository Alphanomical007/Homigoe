import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../models/chat_conversation.dart';
import '../models/chat_message.dart';

/// Service for handling chat operations with Firestore
class ChatService {
  static const String _chatsCollection = 'chats';
  static const String _messagesSubcollection = 'messages';
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();

  /// Create or get existing chat conversation
  Future<ChatConversation> createOrGetConversation({
    required String bookingId,
    required String customerId,
    required String customerName,
    required String providerId,
    required String providerName,
    String? providerPhoto,
    double? providerRating,
    required String serviceName,
  }) async {
    final conversationId = ChatConversation.getConversationId(customerId, providerId, bookingId);
    final docRef = _firestore.collection(_chatsCollection).doc(conversationId);
    
    final doc = await docRef.get();
    
    if (doc.exists) {
      return ChatConversation.fromFirestore(doc);
    } else {
      final conversation = ChatConversation(
        id: conversationId,
        bookingId: bookingId,
        customerId: customerId,
        customerName: customerName,
        providerId: providerId,
        providerName: providerName,
        providerPhoto: providerPhoto,
        providerRating: providerRating,
        serviceName: serviceName,
        createdAt: DateTime.now(),
        lastMessageAt: DateTime.now(),
        lastMessage: 'Chat started',
        lastMessageSenderId: 'system',
      );
      
      await docRef.set(conversation.toFirestore());
      
      // Send initial system message
      await sendMessage(
        conversationId: conversationId,
        senderId: 'system',
        senderName: 'System',
        senderType: 'system',
        message: 'Chat started for $serviceName booking',
        type: MessageType.system,
      );
      
      return conversation;
    }
  }

  /// Send a text message
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String senderName,
    required String senderType,
    required String message,
    MessageType type = MessageType.text,
    String? imageUrl,
  }) async {
    final messageRef = _firestore
        .collection(_chatsCollection)
        .doc(conversationId)
        .collection(_messagesSubcollection)
        .doc();

    final chatMessage = ChatMessage(
      id: messageRef.id,
      senderId: senderId,
      senderName: senderName,
      senderType: senderType,
      message: message,
      timestamp: DateTime.now(),
      type: type,
      imageUrl: imageUrl,
    );

    // Send message
    await messageRef.set(chatMessage.toFirestore());

    // Update conversation last message
    await _firestore.collection(_chatsCollection).doc(conversationId).update({
      'lastMessage': message,
      'lastMessageAt': Timestamp.fromDate(DateTime.now()),
      'lastMessageSenderId': senderId,
    });
  }

  /// Send image message
  Future<void> sendImageMessage({
    required String conversationId,
    required String senderId,
    required String senderName,
    required String senderType,
    required XFile imageFile,
  }) async {
    try {
      // Upload image to Firebase Storage
      final storageRef = _storage
          .ref()
          .child('chat_images')
          .child(conversationId)
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

      final uploadTask = storageRef.putFile(File(imageFile.path));
      final snapshot = await uploadTask;
      final imageUrl = await snapshot.ref.getDownloadURL();

      // Send message with image
      await sendMessage(
        conversationId: conversationId,
        senderId: senderId,
        senderName: senderName,
        senderType: senderType,
        message: 'Image',
        type: MessageType.image,
        imageUrl: imageUrl,
      );
    } catch (e) {
      throw Exception('Failed to send image: $e');
    }
  }

  /// Pick and send image
  Future<void> pickAndSendImage({
    required String conversationId,
    required String senderId,
    required String senderName,
    required String senderType,
    ImageSource source = ImageSource.gallery,
  }) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 80,
      );

      if (image != null) {
        await sendImageMessage(
          conversationId: conversationId,
          senderId: senderId,
          senderName: senderName,
          senderType: senderType,
          imageFile: image,
        );
      }
    } catch (e) {
      throw Exception('Failed to pick and send image: $e');
    }
  }

  /// Get messages stream for a conversation
  Stream<List<ChatMessage>> getMessagesStream(String conversationId) {
    return _firestore
        .collection(_chatsCollection)
        .doc(conversationId)
        .collection(_messagesSubcollection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatMessage.fromFirestore(doc))
          .toList();
    });
  }

  /// Get conversation stream
  Stream<ChatConversation?> getConversationStream(String conversationId) {
    return _firestore
        .collection(_chatsCollection)
        .doc(conversationId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return ChatConversation.fromFirestore(doc);
      }
      return null;
    });
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead({
    required String conversationId,
    required String currentUserId,
  }) async {
    final messagesQuery = await _firestore
        .collection(_chatsCollection)
        .doc(conversationId)
        .collection(_messagesSubcollection)
        .where('senderId', isNotEqualTo: currentUserId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();

    for (final doc in messagesQuery.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    await batch.commit();

    // Update conversation unread count
    await _firestore.collection(_chatsCollection).doc(conversationId).update({
      'unreadCount': 0,
    });
  }

  /// Get user's conversations
  Stream<List<ChatConversation>> getUserConversationsStream(String userId) {
    return _firestore
        .collection(_chatsCollection)
        .where('isActive', isEqualTo: true)
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatConversation.fromFirestore(doc))
          .toList();
    });
  }

  /// Delete conversation
  Future<void> deleteConversation(String conversationId) async {
    // Delete all messages first
    final messagesQuery = await _firestore
        .collection(_chatsCollection)
        .doc(conversationId)
        .collection(_messagesSubcollection)
        .get();

    final batch = _firestore.batch();

    for (final doc in messagesQuery.docs) {
      batch.delete(doc.reference);
    }

    // Delete conversation
    batch.delete(_firestore.collection(_chatsCollection).doc(conversationId));

    await batch.commit();
  }
}