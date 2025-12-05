import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:customer_app/features/chat/models/chat_message.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';

/// Displays individual chat messages for job-scoped chat system (legacy).
/// This widget is used by the old [ChatRoomPage] for job-specific conversations.
/// For the new Phase 2 chat system, use [MessageBubble] instead.
// ignore: use_super_parameters
class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final bool showTimestamp;
  final String readReceiptUserId;
  final VoidCallback? onImageTap;

  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.showTimestamp,
    required this.readReceiptUserId,
    this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = message.isReadBy(readReceiptUserId);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: DesignTokens.spacing16,
          vertical: DesignTokens.spacing4,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Timestamp (if needed)
            if (showTimestamp)
              Padding(
                padding: EdgeInsets.only(bottom: DesignTokens.spacing4),
                child: Text(
                  _formatTimestamp(message.sentAt),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                ),
              ),

            // Message bubble
            Container(
              decoration: BoxDecoration(
                color: isMe
                    ? DesignTokens.primary.withValues(alpha: 0.2)
                    : DesignTokens.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isMe
                      ? DesignTokens.primary.withValues(alpha: 0.3)
                      : DesignTokens.borderSubtle,
                ),
              ),
              padding: EdgeInsets.all(DesignTokens.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Message text
                  if (message.message.isNotEmpty)
                    Text(
                      message.message,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),

                  // Image (if present)
                  if (message.imageUrl != null)
                    Padding(
                      padding: EdgeInsets.only(top: DesignTokens.spacing16),
                      child: GestureDetector(
                        onTap: onImageTap,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            message.imageUrl!,
                            fit: BoxFit.cover,
                            height: 200,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) => Container(
                              height: 200,
                              color: DesignTokens.borderSubtle,
                              child: const Icon(Icons.error_outline),
                            ),
                            loadingBuilder: (_, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                height: 200,
                                color: DesignTokens.borderSubtle,
                                child: const Center(
                                  child: SizedBox(
                                    width: 30,
                                    height: 30,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                  // Time and read receipt
                  Padding(
                    padding: EdgeInsets.only(top: DesignTokens.spacing8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message.timeOnly,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        if (isMe) ...[
                          SizedBox(width: DesignTokens.spacing4),
                          Icon(
                            isRead ? Icons.done_all : Icons.done,
                            size: 14,
                            color: isRead
                                ? DesignTokens.primary
                                : DesignTokens.textMuted,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate =
        DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (messageDate == today) {
      return DateFormat('h:mm a').format(dateTime);
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else if (now.difference(dateTime).inDays < 7) {
      return DateFormat('EEE').format(dateTime);
    } else {
      return DateFormat('MMM d').format(dateTime);
    }
  }
}
