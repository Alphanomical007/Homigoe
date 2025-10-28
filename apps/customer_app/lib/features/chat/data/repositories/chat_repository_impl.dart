import 'package:customer_app/features/chat/data/datasources/chat_firestore_datasource.dart';
import 'package:customer_app/features/chat/domain/models/message.dart';
import 'package:customer_app/features/chat/domain/models/chat_thread.dart';
import 'package:customer_app/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatFirestoreDatasource _datasource;

  ChatRepositoryImpl(this._datasource);

  @override
  Stream<List<ChatThread>> getChatThreads(String userId) {
    return _datasource.getChatThreads(userId);
  }

  @override
  Stream<List<Message>> getMessages(String chatId, {int limit = 50}) {
    return _datasource.getMessages(chatId, limit: limit);
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String text,
    String? imageUrl,
  }) async {
    await _datasource.sendMessage(
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      text: text,
      imageUrl: imageUrl,
    );
  }

  @override
  Future<void> markMessageAsRead(String chatId, String messageId) async {
    await _datasource.markMessageAsRead(chatId, messageId);
  }

  @override
  Future<void> markThreadAsRead(String chatId, String userId) async {
    await _datasource.markThreadAsRead(chatId, userId);
  }

  @override
  Future<String> createChatThread({
    required String userId,
    required String providerId,
    required String serviceId,
    required String serviceName,
    String? providerImageUrl,
    String? providerName,
  }) async {
    return _datasource.createChatThread(
      userId: userId,
      providerId: providerId,
      serviceId: serviceId,
      serviceName: serviceName,
      providerImageUrl: providerImageUrl,
      providerName: providerName,
    );
  }

  @override
  Future<ChatThread?> getChatThread(String chatThreadId) async {
    return _datasource.getChatThread(chatThreadId);
  }

  @override
  Future<String> getOrCreateChatThread({
    required String userId,
    required String providerId,
    required String serviceId,
    required String serviceName,
    String? providerImageUrl,
    String? providerName,
  }) async {
    return _datasource.getOrCreateChatThread(
      userId: userId,
      providerId: providerId,
      serviceId: serviceId,
      serviceName: serviceName,
      providerImageUrl: providerImageUrl,
      providerName: providerName,
    );
  }

  @override
  Future<void> deleteChatThread(String chatThreadId) async {
    await _datasource.deleteChatThread(chatThreadId);
  }

  @override
  Future<List<Message>> searchMessages(String chatId, String query) async {
    return _datasource.searchMessages(chatId, query);
  }
}
