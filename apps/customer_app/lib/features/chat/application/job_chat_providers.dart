import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/job_chat_repository.dart';
import '../models/chat_message.dart';

final jobChatMessagesProvider = StreamProvider.autoDispose
    .family<List<ChatMessage>, String>((ref, jobId) {
  final repository = ref.watch(jobChatRepositoryProvider);
  return repository.watchMessages(jobId);
});
