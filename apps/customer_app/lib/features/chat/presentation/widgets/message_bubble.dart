import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:customer_app/features/chat/domain/models/message.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';

// ignore: use_super_parameters
class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isCurrentUser;
  final VoidCallback? onLongPress;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: DesignTokens.spacing16,
            vertical: DesignTokens.spacing4,
          ),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            color: isCurrentUser
                ? DesignTokens.primary
                : DesignTokens.surfaceMuted,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isCurrentUser ? 16 : 4),
              bottomRight: Radius.circular(isCurrentUser ? 4 : 16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: EdgeInsets.all(DesignTokens.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Message image if available
              if (message.imageUrl != null && message.imageUrl!.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: DesignTokens.spacing8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      message.imageUrl!,
                      fit: BoxFit.cover,
                      height: 150,
                      width: double.infinity,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return SizedBox(
                          height: 150,
                          width: double.infinity,
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 150,
                          width: double.infinity,
                          color: DesignTokens.surfaceMuted,
                          child: const Icon(Icons.broken_image),
                        );
                      },
                    ),
                  ),
                ),

              // Message text
              Text(
                message.text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isCurrentUser
                      ? Colors.white
                      : Colors.black87,
                ),
              ),

              // Timestamp and read status
              Padding(
                padding: EdgeInsets.only(top: DesignTokens.spacing4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('HH:mm').format(message.timestamp),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isCurrentUser
                            ? Colors.white.withValues(alpha: 0.7)
                            : Colors.grey[700],
                      ),
                    ),
                    if (isCurrentUser)
                      Padding(
                        padding: EdgeInsets.only(left: DesignTokens.spacing4),
                        child: Icon(
                          message.read ? Icons.done_all : Icons.done,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}