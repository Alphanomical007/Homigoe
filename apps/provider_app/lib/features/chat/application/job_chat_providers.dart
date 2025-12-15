import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/chat_repository.dart';
import '../domain/models/chat_message.dart';

final jobChatMessagesProvider = StreamProvider.family.autoDispose<List<ChatMessage>, String>((ref, jobId) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.watchMessages(jobId);
});
