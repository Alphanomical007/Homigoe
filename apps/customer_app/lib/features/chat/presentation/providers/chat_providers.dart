import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:customer_app/features/chat/data/datasources/chat_firestore_datasource.dart';
import 'package:customer_app/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:customer_app/features/chat/domain/models/message.dart';
import 'package:customer_app/features/chat/domain/models/chat_thread.dart';
import 'package:customer_app/features/chat/domain/repositories/chat_repository.dart';

// Providers for Firebase instances (should be in a shared location ideally)
final firebaseAuthProvider = Provider((ref) => FirebaseAuth.instance);
final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);

// Datasource provider
final chatFirestoreDatasourceProvider = Provider((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return ChatFirestoreDatasource(firestore);
});

// Repository provider
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final datasource = ref.watch(chatFirestoreDatasourceProvider);
  return ChatRepositoryImpl(datasource);
});

// Get current user ID
final currentUserIdProvider = Provider((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return auth.currentUser?.uid ?? '';
});

// ============ Chat Threads ============

/// Stream of all chat threads for the current user
final chatThreadsProvider = StreamProvider((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  return repository.getChatThreads(userId);
});

/// Get a specific chat thread by ID
final chatThreadProvider = FutureProvider.family<ChatThread?, String>((ref, chatThreadId) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.getChatThread(chatThreadId);
});

/// Create or get chat thread between user and provider
final getOrCreateChatThreadProvider =
    FutureProvider.family<String, GetOrCreateChatThreadParams>((ref, params) async {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.getOrCreateChatThread(
    userId: params.userId,
    providerId: params.providerId,
    serviceId: params.serviceId,
    serviceName: params.serviceName,
    providerImageUrl: params.providerImageUrl,
    providerName: params.providerName,
  );
});

class GetOrCreateChatThreadParams {
  final String userId;
  final String providerId;
  final String serviceId;
  final String serviceName;
  final String? providerImageUrl;
  final String? providerName;

  GetOrCreateChatThreadParams({
    required this.userId,
    required this.providerId,
    required this.serviceId,
    required this.serviceName,
    this.providerImageUrl,
    this.providerName,
  });
}

// ============ Messages ============

/// Stream of messages for a specific chat thread
final messagesProvider = StreamProvider.family<List<Message>, String>((ref, chatId) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.getMessages(chatId);
});

/// Send message provider - triggers when message is sent
final sendMessageProvider = FutureProvider.family<void, SendMessageParams>((ref, params) async {
  final repository = ref.watch(chatRepositoryProvider);
  await repository.sendMessage(
    chatId: params.chatId,
    senderId: params.senderId,
    senderName: params.senderName,
    text: params.text,
    imageUrl: params.imageUrl,
  );
  // Invalidate messages to refresh
  // ignore: unused_result
  ref.refresh(messagesProvider(params.chatId));
});

class SendMessageParams {
  final String chatId;
  final String senderId;
  final String senderName;
  final String text;
  final String? imageUrl;

  SendMessageParams({
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.imageUrl,
  });
}

/// Mark message as read
final markMessageAsReadProvider =
    FutureProvider.family<void, MarkMessageAsReadParams>((ref, params) async {
  final repository = ref.watch(chatRepositoryProvider);
  await repository.markMessageAsRead(params.chatId, params.messageId);
});

class MarkMessageAsReadParams {
  final String chatId;
  final String messageId;

  MarkMessageAsReadParams({
    required this.chatId,
    required this.messageId,
  });
}

/// Mark all messages in thread as read
final markThreadAsReadProvider =
    FutureProvider.family<void, MarkThreadAsReadParams>((ref, params) async {
  final repository = ref.watch(chatRepositoryProvider);
  await repository.markThreadAsRead(params.chatId, params.userId);
  // Invalidate threads to update unread counts
  // ignore: unused_result
  ref.refresh(chatThreadsProvider);
});

class MarkThreadAsReadParams {
  final String chatId;
  final String userId;

  MarkThreadAsReadParams({
    required this.chatId,
    required this.userId,
  });
}

// ============ Search ============

/// Search messages in a chat
final searchMessagesProvider =
    FutureProvider.family<List<Message>, SearchMessagesParams>((ref, params) async {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.searchMessages(params.chatId, params.query);
});

class SearchMessagesParams {
  final String chatId;
  final String query;

  SearchMessagesParams({
    required this.chatId,
    required this.query,
  });
}

// ============ Delete ============

/// Delete chat thread
final deleteChatThreadProvider =
    FutureProvider.family<void, String>((ref, chatThreadId) async {
  final repository = ref.watch(chatRepositoryProvider);
  await repository.deleteChatThread(chatThreadId);
  // Invalidate threads to refresh list
  // ignore: unused_result
  ref.refresh(chatThreadsProvider);
});

// ============ UI State Management ============

/// Selected chat thread ID state
final selectedChatThreadIdProvider = StateProvider<String?>((ref) => null);

/// Message input state for a chat
final messageInputProvider = StateProvider.family<String, String>((ref, chatId) => '');

/// Typing state for a chat
final isTypingProvider = StateProvider.family<bool, String>((ref, chatId) => false);
