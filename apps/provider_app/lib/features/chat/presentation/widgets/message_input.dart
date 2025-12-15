import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../shared/theme/design_tokens.dart';

/// Message input widget for typing and sending messages
class MessageInput extends StatefulWidget {
  final Function(String) onSendMessage;
  final Function(ImageSource) onSendImage;
  final bool isLoading;

  const MessageInput({
    super.key,
    required this.onSendMessage,
    required this.onSendImage,
    this.isLoading = false,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final isTyping = _textController.text.trim().isNotEmpty;
    if (isTyping != _isTyping) {
      setState(() {
        _isTyping = isTyping;
      });
    }
  }

  void _sendMessage() {
    final message = _textController.text.trim();
    if (message.isNotEmpty && !widget.isLoading) {
      widget.onSendMessage(message);
      _textController.clear();
      setState(() {
        _isTyping = false;
      });
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: DesignTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildImageOptionsSheet(),
    );
  }

  Widget _buildImageOptionsSheet() {
    return SafeArea(
      child: Wrap(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: DesignTokens.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: DesignTokens.textMuted.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Select Image Source',
                  style: DesignTokens.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          
          // Options
          ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: DesignTokens.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.camera_alt,
                color: DesignTokens.primary,
              ),
            ),
            title: Text(
              'Camera',
              style: DesignTokens.bodyLarge.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              'Take a photo',
              style: DesignTokens.bodySmall.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              widget.onSendImage(ImageSource.camera);
            },
          ),
          
          ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.photo_library,
                color: Colors.green,
              ),
            ),
            title: Text(
              'Gallery',
              style: DesignTokens.bodyLarge.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              'Choose from gallery',
              style: DesignTokens.bodySmall.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              widget.onSendImage(ImageSource.gallery);
            },
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        border: Border(
          top: BorderSide(
            color: DesignTokens.borderSubtle.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Attachment button
              GestureDetector(
                onTap: widget.isLoading ? null : _showImageOptions,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: widget.isLoading
                        ? DesignTokens.textMuted.withValues(alpha: 0.2)
                        : DesignTokens.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Icon(
                    Icons.add,
                    color: widget.isLoading
                        ? DesignTokens.textMuted
                        : DesignTokens.primary,
                    size: 24,
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Text input
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: DesignTokens.surfaceMuted.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _focusNode.hasFocus
                          ? DesignTokens.primary.withValues(alpha: 0.5)
                          : DesignTokens.borderSubtle.withValues(alpha: 0.3),
                    ),
                  ),
                  child: TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    enabled: !widget.isLoading,
                    maxLines: 4,
                    minLines: 1,
                    textCapitalization: TextCapitalization.sentences,
                    style: DesignTokens.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: DesignTokens.bodyMedium.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Send button
              GestureDetector(
                onTap: (_isTyping && !widget.isLoading) ? _sendMessage : null,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (_isTyping && !widget.isLoading)
                        ? DesignTokens.primary
                        : DesignTokens.textMuted.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: widget.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Icon(
                          Icons.send_rounded,
                          color: (_isTyping && !widget.isLoading)
                              ? Colors.white
                              : DesignTokens.textMuted,
                          size: 20,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
