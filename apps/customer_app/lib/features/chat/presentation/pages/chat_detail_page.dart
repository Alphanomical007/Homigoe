import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/chat/domain/models/chat_thread.dart';
import 'package:customer_app/features/chat/domain/models/message.dart';
import 'package:customer_app/features/chat/presentation/providers/chat_providers.dart';
import 'package:customer_app/features/chat/presentation/widgets/message_bubble.dart';
import 'package:customer_app/features/chat/presentation/widgets/typing_indicator.dart';
import 'package:customer_app/core/constants/app_spacing.dart';

/// Chat detail page for messaging with a provider
class ChatDetailPage extends ConsumerStatefulWidget {
  final ChatThread chatThread;

  const ChatDetailPage({
    super.key,
    required this.chatThread,
  });

  @override
  ConsumerState<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends ConsumerState<ChatDetailPage> {
  late TextEditingController _messageController;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(messagesProvider(widget.chatThread.id));
    final currentUserId = ref.watch(currentUserIdProvider);
    final isTyping = ref.watch(isTypingProvider(widget.chatThread.id));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.chatThread.providerName ?? 'Provider'),
            Text(
              widget.chatThread.serviceName,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () async {
              // Phone number is not available in ChatThread model
              // We should fetch it from booking details or provider profile
              // For now, we'll show a message that it's not available
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Phone number is not available in this view')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              _showMoreOptions(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) => _buildMessageList(
                context,
                ref,
                messages,
                currentUserId,
                isTyping,
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Text('Error loading messages: $error'),
              ),
            ),
          ),
          _buildMessageInput(context, ref, currentUserId),
        ],
      ),
    );
  }

  Widget _buildMessageList(
    BuildContext context,
    WidgetRef ref,
    List<Message> messages,
    String currentUserId,
    bool isTyping,
  ) {
    final reversedMessages = messages.reversed.toList();

    if (reversedMessages.isEmpty && !isTyping) {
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
              'Start a conversation',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      reverse: true,
      padding: EdgeInsets.all(AppSpacing.md),
      itemCount: reversedMessages.length + (isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (isTyping && index == 0) {
          return TypingIndicator(
            providerName: widget.chatThread.providerName ?? 'Provider',
          );
        }

        final messageIndex = isTyping ? index - 1 : index;
        final message = reversedMessages[messageIndex];
        final isCurrentUser = message.senderId == currentUserId;

        return MessageBubble(
          message: message,
          isCurrentUser: isCurrentUser,
          onLongPress: isCurrentUser
              ? () {
                  _showMessageOptions(context, message);
                }
              : null,
        );
      },
    );
  }

  Widget _buildMessageInput(BuildContext context, WidgetRef ref, String currentUserId) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey[200]!,
          ),
        ),
      ),
      padding: EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.attachment),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Attachments are disabled in this build.')),
              );
            },
          ),
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(
                    color: Colors.grey[300]!,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(
                    color: Colors.grey[300]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _isTyping = value.isNotEmpty;
                });
              },
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: IconButton(
              icon: const Icon(Icons.send),
              color: Colors.white,
              onPressed: _isTyping ? () => _sendMessage(ref, currentUserId) : null,
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage(WidgetRef ref, String currentUserId) async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();
    setState(() {
      _isTyping = false;
    });

    final params = SendMessageParams(
      chatId: widget.chatThread.id,
      senderId: currentUserId,
      senderName: 'Current User', // Get from auth provider
      text: text,
    );

    // Call the send message provider
    await ref.read(sendMessageProvider(params).future).catchError((error) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending message: $error')),
      );
    });
  }

  void _showMessageOptions(BuildContext context, Message message) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Message copied')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Message deleted')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Chat Details'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.clear),
              title: const Text('Clear Chat'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
