import 'package:customer_app/features/chat/domain/models/message.dart';
import 'package:customer_app/features/chat/domain/models/chat_thread.dart';

abstract class ChatRepository {
  /// Get all chat threads for a user
  Stream<List<ChatThread>> getChatThreads(String userId);

  /// Get messages for a specific chat thread
  Stream<List<Message>> getMessages(String chatId, {int limit = 50});

  /// Send a new message
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String text,
    String? imageUrl,
  });

  /// Mark a message as read
  Future<void> markMessageAsRead(String chatId, String messageId);

  /// Mark all messages in a thread as read
  Future<void> markThreadAsRead(String chatId, String userId);

  /// Create a new chat thread
  Future<String> createChatThread({
    required String userId,
    required String providerId,
    required String serviceId,
    required String serviceName,
    String? providerImageUrl,
    String? providerName,
  });

  /// Get a specific chat thread
  Future<ChatThread?> getChatThread(String chatThreadId);

  /// Get or create a chat thread between user and provider
  Future<String> getOrCreateChatThread({
    required String userId,
    required String providerId,
    required String serviceId,
    required String serviceName,
    String? providerImageUrl,
    String? providerName,
  });

  /// Delete a chat thread
  Future<void> deleteChatThread(String chatThreadId);

  /// Search messages in a chat
  Future<List<Message>> searchMessages(String chatId, String query);
}
