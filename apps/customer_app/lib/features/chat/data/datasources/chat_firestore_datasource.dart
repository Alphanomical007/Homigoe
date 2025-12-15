import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer_app/features/chat/domain/models/message.dart';
import 'package:customer_app/features/chat/domain/models/chat_thread.dart';

class ChatFirestoreDatasource {
  final FirebaseFirestore _firestore;

  ChatFirestoreDatasource(this._firestore);

  /// Reference to chats collection
  CollectionReference<Map<String, dynamic>> get _chatsCollection =>
      _firestore.collection('bookings');

  /// Reference to messages subcollection for a specific chat
  CollectionReference<Map<String, dynamic>> _messagesCollection(String chatId) =>
      _chatsCollection.doc(chatId).collection('messages');

  /// Get all chat threads for a user
  Stream<List<ChatThread>> getChatThreads(String userId) {
    return _chatsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatThread.fromFirestore(doc))
            .toList());
  }

  /// Get messages for a specific chat thread with pagination
  Stream<List<Message>> getMessages(String chatId, {int limit = 50}) {
    return _messagesCollection(chatId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Message.fromFirestore(doc))
            .toList());
  }

  /// Send a new message to a chat thread
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String text,
    String? imageUrl,
  }) async {
    final now = DateTime.now();

    // Add message to messages subcollection
    await _messagesCollection(chatId).add(Message(
      id: '', // Will be assigned by Firestore
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      text: text,
      timestamp: now,
      read: false,
      imageUrl: imageUrl,
    ).toFirestore());

    // Update chat thread with last message
    await _chatsCollection.doc(chatId).update({
      'lastMessage': text,
      'lastMessageTime': Timestamp.fromDate(now),
    });
  }

  /// Mark a specific message as read
  Future<void> markMessageAsRead(String chatId, String messageId) async {
    await _messagesCollection(chatId).doc(messageId).update({'read': true});
  }

  /// Mark all messages in a thread as read for the current user
  Future<void> markThreadAsRead(String chatId, String userId) async {
    final messages = await _messagesCollection(chatId)
        .where('senderId', isNotEqualTo: userId)
        .get();

    for (final doc in messages.docs) {
      await doc.reference.update({'read': true});
    }

    // Reset unread count
    await _chatsCollection.doc(chatId).update({'unreadCount': 0});
  }

  /// Create a new chat thread
  Future<String> createChatThread({
    required String userId,
    required String providerId,
    required String serviceId,
    required String serviceName,
    String? providerImageUrl,
    String? providerName,
  }) async {
    final now = DateTime.now();

    final docRef = await _chatsCollection.add(ChatThread(
      id: '', // Will be assigned by Firestore
      userId: userId,
      providerId: providerId,
      serviceId: serviceId,
      serviceName: serviceName,
      lastMessage: '',
      lastMessageTime: now,
      unreadCount: 0,
      providerImageUrl: providerImageUrl,
      providerName: providerName,
    ).toFirestore());

    return docRef.id;
  }

  /// Get a specific chat thread
  Future<ChatThread?> getChatThread(String chatThreadId) async {
    final doc = await _chatsCollection.doc(chatThreadId).get();
    if (!doc.exists) {
      return null;
    }
    return ChatThread.fromFirestore(doc);
  }

  /// Get or create a chat thread between user and provider
  Future<String> getOrCreateChatThread({
    required String userId,
    required String providerId,
    required String serviceId,
    required String serviceName,
    String? providerImageUrl,
    String? providerName,
  }) async {
    // Query for existing chat thread
    final existingQuery = await _chatsCollection
        .where('userId', isEqualTo: userId)
        .where('providerId', isEqualTo: providerId)
        .where('serviceId', isEqualTo: serviceId)
        .limit(1)
        .get();

    if (existingQuery.docs.isNotEmpty) {
      return existingQuery.docs.first.id;
    }

    // Create new thread if it doesn't exist
    return createChatThread(
      userId: userId,
      providerId: providerId,
      serviceId: serviceId,
      serviceName: serviceName,
      providerImageUrl: providerImageUrl,
      providerName: providerName,
    );
  }

  /// Delete a chat thread
  Future<void> deleteChatThread(String chatThreadId) async {
    // Delete all messages first
    final messages = await _messagesCollection(chatThreadId).get();
    for (final doc in messages.docs) {
      await doc.reference.delete();
    }

    // Delete the chat thread
    await _chatsCollection.doc(chatThreadId).delete();
  }

  /// Search messages in a chat (basic text search)
  Future<List<Message>> searchMessages(String chatId, String query) async {
    final messages = await _messagesCollection(chatId)
        .where('text', isGreaterThanOrEqualTo: query)
        .where('text', isLessThan: '$query\u{FFFF}')
        .get();

    return messages.docs.map((doc) => Message.fromFirestore(doc)).toList();
  }

  /// Get unread message count for a user across all chats
  Future<int> getTotalUnreadCount(String userId) async {
    final threads = await _chatsCollection
        .where('userId', isEqualTo: userId)
        .get();

    int totalUnread = 0;
    for (final thread in threads.docs) {
      totalUnread += thread['unreadCount'] as int? ?? 0;
    }

    return totalUnread;
  }

  /// Increment unread count for a chat
  Future<void> incrementUnreadCount(String chatId) async {
    await _chatsCollection.doc(chatId).update({
      'unreadCount': FieldValue.increment(1),
    });
  }
}
