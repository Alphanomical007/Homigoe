import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../models/chat_message.dart';

/// Message bubble widget for displaying chat messages
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final bool showTimestamp;
  final VoidCallback? onImageTap;
  final String? readReceiptUserId;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.showTimestamp = false,
    this.onImageTap,
    this.readReceiptUserId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        left: isMe ? 64 : 16,
        right: isMe ? 16 : 64,
        bottom: 8,
        top: 4,
      ),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Message bubble
          _buildMessageBubble(context),
          
          // Timestamp
          if (showTimestamp) _buildTimestamp(),
        ],
      ),
    );
  }

  /// Build the main message bubble
  Widget _buildMessageBubble(BuildContext context) {
    if (message.type == MessageType.system) {
      return _buildSystemMessage();
    }

    return Container(
      decoration: BoxDecoration(
        color: _getBubbleColor(),
        borderRadius: _getBubbleBorderRadius(),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicWidth(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
            minWidth: 60,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: message.type == MessageType.image
              ? _buildImageMessage(context)
              : _buildTextMessage(),
        ),
      ),
    );
  }

  /// Build text message content
  Widget _buildTextMessage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Message text
        Text(
          message.message,
          style: AppTextStyles.bodyMedium.copyWith(
            color: _getTextColor(),
            height: 1.4,
          ),
        ),
        
        const SizedBox(height: 4),
        
        // Time and read status
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              message.timeOnly,
              style: AppTextStyles.bodySmall.copyWith(
                color: _getTextColor().withValues(alpha: 0.7),
                fontSize: 11,
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 4),
              Icon(
                _hasBeenRead ? Icons.done_all : Icons.done,
                size: 14,
                color: _hasBeenRead
                    ? AppColors.primary
                    : _getTextColor().withValues(alpha: 0.7),
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// Build image message content
  Widget _buildImageMessage(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Image
        GestureDetector(
          onTap: onImageTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              constraints: const BoxConstraints(
                maxWidth: 200,
                maxHeight: 200,
              ),
              child: message.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: message.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 200,
                        height: 200,
                        color: Colors.grey[300],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 200,
                        height: 200,
                        color: Colors.grey[300],
                        child: const Icon(Icons.error),
                      ),
                    )
                  : Container(
                      width: 200,
                      height: 200,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image),
                    ),
            ),
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Time and read status
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              message.timeOnly,
              style: AppTextStyles.bodySmall.copyWith(
                color: _getTextColor().withValues(alpha: 0.7),
                fontSize: 11,
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 4),
              Icon(
                _hasBeenRead ? Icons.done_all : Icons.done,
                size: 14,
                color: _hasBeenRead
                    ? AppColors.primary
                    : _getTextColor().withValues(alpha: 0.7),
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// Build system message
  Widget _buildSystemMessage() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        message.message,
        textAlign: TextAlign.center,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textSecondary,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  /// Build timestamp
  Widget _buildTimestamp() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        message.formattedTime,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textSecondary,
          fontSize: 11,
        ),
      ),
    );
  }

  /// Get bubble background color
  Color _getBubbleColor() {
    if (message.type == MessageType.system) {
      return AppColors.background.withValues(alpha: 0.8);
    }
    
    return isMe 
        ? AppColors.primary
        : AppColors.surface;
  }

  /// Get text color
  Color _getTextColor() {
    if (message.type == MessageType.system) {
      return AppColors.textSecondary;
    }
    
    return isMe 
        ? AppColors.textOnPrimary
        : AppColors.textPrimary;
  }

  bool get _hasBeenRead {
    final readTarget = readReceiptUserId;
    if (readTarget != null && readTarget.isNotEmpty) {
      return message.isReadBy(readTarget);
    }
    return message.isRead;
  }

  /// Get bubble border radius
  BorderRadius _getBubbleBorderRadius() {
    const defaultRadius = 20.0;
    const smallRadius = 8.0;
    
    if (message.type == MessageType.system) {
      return BorderRadius.circular(16);
    }
    
    return BorderRadius.only(
      topLeft: const Radius.circular(defaultRadius),
      topRight: const Radius.circular(defaultRadius),
      bottomLeft: Radius.circular(isMe ? defaultRadius : smallRadius),
      bottomRight: Radius.circular(isMe ? smallRadius : defaultRadius),
    );
  }
}