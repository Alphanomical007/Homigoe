import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/chat/domain/models/chat_thread.dart';
import 'package:customer_app/features/chat/presentation/providers/chat_providers.dart';
import 'package:customer_app/features/chat/presentation/pages/chat_detail_page.dart';
import 'package:intl/intl.dart';

/// Chat list page showing all conversations
// ignore: use_super_parameters
class ChatListPage extends ConsumerWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatThreadsAsync = ref.watch(chatThreadsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        elevation: 0,
      ),
      body: chatThreadsAsync.when(
        data: (threads) => _buildChatList(context, ref, threads),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Text('Error loading chats: $error'),
        ),
      ),
    );
  }

  Widget _buildChatList(
    BuildContext context,
    WidgetRef ref,
    List<ChatThread> threads,
  ) {
    if (threads.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No messages yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start a conversation with a service provider',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: threads.length,
      itemBuilder: (context, index) {
        final thread = threads[index];
        return _buildChatThreadTile(context, thread);
      },
    );
  }

  Widget _buildChatThreadTile(BuildContext context, ChatThread thread) {
    final timeFormat = DateFormat('HH:mm');
    final dateFormat = DateFormat('dd/MM/yy');
    final now = DateTime.now();
    final lastMessageDate = thread.lastMessageTime;

    String timeString;
    if (now.difference(lastMessageDate).inDays == 0) {
      // Today
      timeString = timeFormat.format(lastMessageDate);
    } else if (now.difference(lastMessageDate).inDays == 1) {
      // Yesterday
      timeString = 'Yesterday';
    } else if (now.difference(lastMessageDate).inDays < 7) {
      // This week
      timeString = DateFormat('EEE').format(lastMessageDate);
    } else {
      // Older
      timeString = dateFormat.format(lastMessageDate);
    }

    return ListTile(
      leading: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: Colors.grey[300],
        ),
        child: thread.providerImageUrl != null && thread.providerImageUrl!.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.network(
                  thread.providerImageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(
                        Icons.person,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              )
            : Center(
                child: Icon(
                  Icons.person,
                  color: Colors.grey[600],
                ),
              ),
      ),
      title: Text(
        thread.providerName ?? 'Provider',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        thread.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.grey[600],
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            timeString,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          if (thread.unreadCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  thread.unreadCount.toString(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ChatDetailPage(chatThread: thread),
          ),
        );
      },
      onLongPress: () {
        _showChatOptions(context, thread);
      },
    );
  }

  void _showChatOptions(BuildContext context, ChatThread thread) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete Chat'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context, thread);
              },
            ),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Block Provider'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Provider blocked')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, ChatThread thread) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Chat'),
        content: const Text('Are you sure you want to delete this conversation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chat deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
